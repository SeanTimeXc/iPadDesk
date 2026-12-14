# iPadDesk

[English](README.md) · **简体中文** · [使用与排障](docs/guide.zh-CN.md) · [更新记录](CHANGELOG.md)

![iPadDesk 示意图，一幅连续的风景从 Mac 显示器延伸至 iPad](docs/ipaddesk.svg)

[![macOS 构建与测试](https://github.com/SeanTimeXc/iPadDesk/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/SeanTimeXc/iPadDesk/actions/workflows/ci.yml)
[MIT 许可证](LICENSE) · macOS 13+ · 简体中文与英文

**插上 USB 线，让 iPad 自动接回 Mac 扩展屏。想用 Mac 的键盘和鼠标操作 iPad 上的 App 时，随时暂停。**

iPadDesk 是一个 macOS 菜单栏应用。首次配对后，插入 USB 线、打开应用或唤醒 Mac 时，它会尝试恢复[苹果随航](https://support.apple.com/zh-cn/102597)。一旦暂停，重新插线、唤醒和重启都不会取消你的选择。

> **早期版本 · 0.1.1**　应用依赖苹果的私有框架 SidecarCore，系统更新可能影响兼容性。请先确认系统自带的随航可以正常使用。首次配对时，Mac 需要有可用的显示器。

## 开始使用

准备一台运行 macOS 13 或更高版本的 Mac、一台支持随航的 iPad 和一根能传输数据的 USB 线。两台设备应登录同一个 Apple 账户，iPad 需要信任这台 Mac。

**[下载 iPadDesk 0.1.1 安装包](https://github.com/SeanTimeXc/iPadDesk/releases/download/v0.1.1/iPadDesk-0.1.1-universal.dmg)** · Apple 芯片与 Intel 通用版 · [SHA-256 校验文件](https://github.com/SeanTimeXc/iPadDesk/releases/download/v0.1.1/iPadDesk-0.1.1-universal.dmg.sha256) · [发布说明](https://github.com/SeanTimeXc/iPadDesk/releases/tag/v0.1.1)

打开 DMG，将 **iPadDesk** 拖到 **应用程序**，推出磁盘映像，再从“应用程序”打开。菜单栏里会出现 **iPad**。无需安装开发工具或自己编译。

### 首次打开被拦截怎么办

此预览版使用临时签名，未经 Apple 公证。菜单栏里已有 **iPad** 时，直接进入配对步骤。

> 仅当系统提示无法验证应用，且你已[校验下载文件](docs/guide.zh-CN.md#校验下载文件)并信任来源时，才考虑继续。若提示检测到恶意软件、应用已损坏或会损坏电脑，请停止安装。

1. 在验证提示中点 **完成** 或 **好**。
2. 进入 **系统设置 → 隐私与安全性**，向下滚动到 **安全性**。
3. 核对应用名是 **iPadDesk**，点旁边的 **仍要打开**，按系统提示验证身份后点 **打开**。请保持系统安全防护开启。

![首次打开示意图，点完成后，在隐私与安全性中找到 iPadDesk 旁的仍要打开](docs/images/first-open.zh-CN.png)

[找不到“仍要打开”？](docs/guide.zh-CN.md#首次打开被拦截) · [苹果官方截图与说明](https://support.apple.com/zh-cn/102445)

<details>
<summary>自行从源码构建</summary>

构建使用苹果命令行工具，若尚未安装，请先运行 `xcode-select --install` 并等待安装完成。

```sh
git clone https://github.com/SeanTimeXc/iPadDesk.git
cd iPadDesk
make install
open "$HOME/Applications/iPadDesk.app"
```

`make install` 会运行测试、编译、本机签名并将应用复制到个人“应用程序”目录。已有同名应用时会停止。无需管理员权限，也不用安装包管理器。

</details>

### 首次配对

1. 只用 USB 接入 **一台已解锁的 iPad**。在 **系统设置 → 显示器** 里选择这台 iPad，将用途设为 **扩展显示器**。确认 iPad 上出现了 Mac 桌面。
2. 点击 Mac 菜单栏的 **iPad → 配对这台 iPad…**，核对设备名，把**接线的 iPad** 上显示的四位数字输入 Mac 并点 **配对**。数字若出现在其他屏幕上，请取消。
3. 希望每次登录后自动运行，可勾选 **登录时打开**。应用运行期间才会响应插线和唤醒事件。

[查看首次配对截图](docs/guide.zh-CN.md#首次连接) · [查看暂停和恢复截图](docs/guide.zh-CN.md#切换模式)

## 日常操作

| 想做什么 | 如何操作 |
| --- | --- |
| 用 iPad 扩展桌面 | 插上配对设备。若未连接，解锁 iPad 并点击 **恢复自动扩展并立即连接**。 |
| 共享键鼠，操作 iPad 上的 App | 点击 **暂停自动连接，切换键盘鼠标…**，在打开的显示器设置中找到 **连接键盘和鼠标**，选中 iPad。 |
| 持续保留手动选择 | 菜单栏显示 **iPad ‖** 表示已暂停。只有点击恢复才会重新开启自动连接。 |
| 结束随航 | 自动模式下拔线或手动暂停后，应用会复查两次。若提示随航可能仍在显示，请在 **控制中心 → 屏幕镜像** 中断开，确认画面消失再拿走 iPad。 |

如果 Mac 处于唤醒状态、USB 仍接着，直接在系统里断开随航也可能触发暂停。意外掉线会出现相同现象。[查看如何恢复连接、更新或卸载](docs/guide.zh-CN.md)。

## 隐私与使用范围

- **设备配对保存在本机。** 应用在用户偏好设置中保存两个设备标识的 SHA-256 摘要和暂停状态。没有统计上报、独立网络客户端、内置第三方库或自动更新器。
- **登录启动由你决定。** 应用保留系统原有的通用控制开关。画面传输由 macOS 负责。
- **一次配对一台 iPad。** USB 用于触发自动连接，无法保证画面只走有线。应用不支持无屏引导或显示 Mac 登录界面。

## 参与开发

`make check` 会运行状态与模拟会话测试，检查中英文菜单，构建应用并验证本机签名。自动检查无需连接 iPad，真实设备上的随航表现需要单独验证。

[贡献指南](CONTRIBUTING.md) · [工作原理](docs/architecture.md) · [报告问题](https://github.com/SeanTimeXc/iPadDesk/issues/new/choose) · [安全说明](SECURITY.md)

## 致谢与许可

USB 自动连接的使用思路来自 [AutoSidecar](https://github.com/koonweee/auto-ipad-sidecar)，随航自动化的背景资料可参考 [SidecarLauncher](https://github.com/Ocasio-J/SidecarLauncher)。iPadDesk 可使用苹果系统框架独立构建。项目由社区维护，与 Apple 无隶属关系。

[MIT 许可证](LICENSE) © 2026 SeanTimeXc
