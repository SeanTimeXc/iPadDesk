# How iPadDesk works · 工作原理

[English guide](guide.md) · [中文指南](guide.zh-CN.md)

```mermaid
stateDiagram-v2
    [*] --> Unpaired
    Unpaired --> Checking: Confirm active USB + Sidecar pair
    Checking --> Extended: Display verified
    Checking --> Waiting: Attempts exhausted
    Extended --> Waiting: USB removed
    Waiting --> Checking: Attach or wake with USB
    Extended --> Paused: Pause or sustained display loss
    Checking --> Paused: Pause
    Waiting --> Paused: Pause
    Paused --> Paused: Wake, replug or relaunch
    Paused --> Checking: Resume with USB
    Paused --> Waiting: Resume without USB
```

| Source | Responsibility | 职责 |
| --- | --- | --- |
| [Identity.h](../Sources/Identity.h) | Enumerate USB iPads and hash identifiers | 枚举 USB iPad，对设备标识计算摘要 |
| [Sidecar.h](../Sources/Sidecar.h) | Check private selectors, identify the target, detach a mirror follower | 检查私有接口，匹配目标，解除镜像副屏关系 |
| [Mode.h](../Sources/Mode.h) | Pause and sleep rules, cancellation tokens | 暂停、睡眠和过期任务处理 |
| [Desk.m](../Sources/Desk.m) | Menu, confirmation, login registration, notifications and retries | 菜单、配对确认、登录项、系统通知与重试 |
| [State](../Tests/Tests.m) · [Sessions](../Tests/SessionTests.m) | State checks and event handlers with simulated hardware | 用模拟设备验证状态与事件处理 |

## Invariants · 关键约束

1. **Pair deliberately.** During pairing, enter the transient digits shown on one independent Sidecar display and verify the wired iPad. Re-read both after the dialog and reject a changed selection. Later connection requests match the saved digest, never a name.
2. **Bound retries.** The main queue handles events. A generation counter invalidates scheduled work after unplug, sleep or a mode switch. An eligible cycle makes at most three connection attempts. A completion callback cannot start another retry chain.
3. **Respect a pause.** While awake and tethered, the app rechecks a lost display after two seconds. Persistent loss pauses reconnection because the system does not reliably report the reason. An explicit pause is the most predictable way to switch.
4. **Leave other displays alone.** Only change the mirror relationship of the paired iPad when it is a mirror follower. If the app cannot verify the layout, it asks for manual selection. Turning a display into the main screen and creating virtual monitors are out of scope.

1. **明确配对。** 确认时要求一台 USB iPad 和一个独立的随航扩展屏，并输入屏幕上的临时数字。确认框关闭后重新读取两个标识，发生变化则取消配对。后续只按摘要匹配，不按设备名猜测。
2. **限制重试。** 主队列处理事件。拔线、休眠或切换模式会更新任务编号，使旧回调失效。每轮最多请求连接三次。连接回调不会再启动新一轮重试。
3. **尊重暂停。** Mac 清醒、USB 仍连接时，发现随航消失后等待两秒复核。由于系统无法可靠区分断开原因，持续断开会暂停自动连接。建议优先使用菜单中的暂停。
4. **只调整配对的副屏。** 仅尝试解除配对 iPad 的镜像副屏关系。无法确认布局时提示手动选择，不改主屏，不创建虚拟显示器。

## Disconnect checks · 断开复查

USB enumeration failures trigger two bounded retries. On detach or pause, request a disconnect only for the paired target. Poll at half-second intervals for up to four seconds and require two consecutive empty Sidecar readings with the last display offline. A resume or new connection cancels old checks. No callback alone is sufficient.

收到 USB 事件后查询失败最多重试两次。拔线或暂停时仅请求断开配对目标，每半秒核对一次，最长四秒。需连续两次确认随航列表为空且上次显示器已离线。恢复或新连接会取消旧检查，单次成功回调不能确认断开。
