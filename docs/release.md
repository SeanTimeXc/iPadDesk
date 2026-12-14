## iPadDesk v0.1.1

**[Download the universal DMG](https://github.com/SeanTimeXc/iPadDesk/releases/download/v0.1.1/iPadDesk-0.1.1-universal.dmg)** · [SHA-256 file](https://github.com/SeanTimeXc/iPadDesk/releases/download/v0.1.1/iPadDesk-0.1.1-universal.dmg.sha256) · macOS 13+ · Apple silicon & Intel

### English

- **Pair once.** Set the wired iPad to Extended Display. Choose **iPad → Pair This iPad…** and enter the four digits visible on that iPad. Cancel if they appear on another device. The code is temporary. Existing public v0.1.0 pairings and the pause setting carry over. Changing USB ports needs no new pairing.
- **Check before walking away.** After unplugging in automatic mode or choosing Pause, iPadDesk checks twice that the session has disappeared and the last known display is offline. If it cannot confirm, check Displays and disconnect manually. Sidecar can continue over Wi-Fi.
- **Release checks.** CI scans source, history and PNG metadata. The release workflow downloads and checks both draft assets before publishing.

Drag the app to Applications, eject the DMG and open the installed app. This preview is ad hoc signed and has no Apple notarization. Verify the download and source before making a per-app exception. For an unverified-developer warning, dismiss it, open **System Settings → Privacy & Security**, find iPadDesk, and choose **Open Anyway**. Stop if macOS reports malware or damage. [Apple guidance](https://support.apple.com/en-us/102445) · [Illustrated guide](https://github.com/SeanTimeXc/iPadDesk/blob/@SOURCE@/docs/guide.md)

![First launch on macOS](https://raw.githubusercontent.com/SeanTimeXc/iPadDesk/@SOURCE@/docs/images/first-open.en.png)

### 简体中文

- **首次配对。** 先把接线的 iPad 设为扩展显示器，点击菜单栏的 **iPad → 配对这台 iPad…**，输入这台 iPad 上显示的四位数字。若数字出现在别处，请取消。数字不会保存。公开版 v0.1.0 的配对和暂停状态会保留，换 USB 接口也无需重配。
- **断开复查。** 自动模式下拔线或手动暂停后，应用会连续两次检查随航会话及上次显示器的状态。无法确认时，请在显示器设置中手动断开，并确认 iPad 已不再显示 Mac 画面。
- **发布保护。** 自动扫描源码、提交历史和 PNG 元数据。发布前重新下载草稿里的安装包和校验文件，逐字节比对。

将应用拖到“应用程序”，推出磁盘映像并打开应用。本版使用临时签名，未经 Apple 公证。请先核对下载来源和校验值。如果系统提示无法验证开发者，关闭提示，进入 **系统设置 → 隐私与安全性**，找到 iPadDesk 后点 **仍要打开**。如提示恶意软件或文件损坏，请停止安装。[Apple 说明](https://support.apple.com/zh-cn/102445) · [图文使用指南](https://github.com/SeanTimeXc/iPadDesk/blob/@SOURCE@/docs/guide.zh-CN.md)

![首次打开说明](https://raw.githubusercontent.com/SeanTimeXc/iPadDesk/@SOURCE@/docs/images/first-open.zh-CN.png)

### Verification · 校验

DMG SHA-256

    @SHA256@

[Source · 源码](https://github.com/SeanTimeXc/iPadDesk/tree/@SOURCE@) · [Build · 构建](https://github.com/SeanTimeXc/iPadDesk/actions/runs/@RUN@)

Simulated sessions tested. Physical Sidecar behavior depends on macOS and was not tested on hardware for this preview.

本次使用模拟设备测试，未进行真机随航验证。随航私有接口可能随系统版本变化。
