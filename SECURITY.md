# Security and privacy · 安全与隐私

## Reporting privately · 私下反馈

If the repository's [Security tab](https://github.com/SeanTimeXc/iPadDesk/security) offers **Report a vulnerability**, use that private form. Otherwise, open a public issue asking the maintainer for a private contact channel. Leave the technical details out of the public request. Do not include Apple Account details, device names, serial numbers, pairing digests, preferences or unredacted logs.

如果仓库的 [Security 页面](https://github.com/SeanTimeXc/iPadDesk/security) 提供 **Report a vulnerability**，请通过该私密表单反馈。否则请先开一个仅请求私密联系方式的 Issue，公开内容中不要包含问题细节。请勿上传 Apple 账户、设备名称、序列号、配对摘要、偏好文件或未脱敏的日志。

## What to review · 审查范围

- **Pairing.** A USB serial and a Sidecar identifier are read in memory. The device name appears in the confirmation dialog. The app saves two domain-separated SHA-256 digests and a pause flag in local preferences. Digests are persistent identifiers. Treat them as private.
- **Authority.** The app runs as the current user. It asks the system to connect or disconnect Sidecar and can change the paired iPad's mirroring relationship for the session. Login startup is opt-in. No root access, Accessibility or Screen Recording permission is requested by the app.
- **Transport.** macOS controls the connection and may use Wi-Fi. Verify the session ended before moving the iPad out of sight. A cable event is not proof of disconnection.
- **Build.** The [release workflow](.github/workflows/dmg.yml) builds the selected main commit on a GitHub-hosted Mac. It checks the disk image contents and verifies a copy of the app from the mounted volume. The pairing code appears only during enrollment. A separate job uploads the DMG and checksum, then compares both downloads with the originals. [Verify your download](docs/guide.md#verify-the-download). The app has an ad hoc signature, no Developer ID signature and no Apple notarization. The checksum and signature do not authenticate the publisher. Keep macOS security protections enabled.

- **配对。** USB 序列号与随航标识仅在内存中读取，设备名用于确认弹窗。应用在本机偏好中保存两个按用途区分的 SHA-256 摘要和暂停状态。摘要可用于持续识别设备，请不要对外分享。
- **权限。** 程序以当前用户身份运行，可请求连接、断开随航，或在当前会话中解除目标 iPad 的镜像关系。登录启动由用户选择。应用不申请管理员、辅助功能或录屏权限。
- **传输。** macOS 管理画面传输，可能使用 Wi-Fi。拿走 iPad 前请确认随航已经结束。仅凭拔线无法确认断开。
- **构建。** [发布流程](.github/workflows/dmg.yml)在 GitHub 托管的 Mac 上从选定的主分支提交构建应用，检查磁盘映像内容并验证从挂载卷复制的应用。独立任务将 DMG 上传至草稿 和校验文件，再下载两者与原件比对。请[校验下载文件](docs/guide.zh-CN.md#校验下载文件)。应用使用临时签名，没有 Developer ID 签名和 Apple 公证。校验值和临时签名都无法验证发布者身份。请保持 macOS 的安全防护开启。


## Checks · 复查

The four digits help you recognize the wired iPad and never enter preferences. The two identifiers still depend on your visual confirmation. After a requested disconnect the app checks for two consecutive empty Sidecar lists and an offline display. Check the physical screen before handing the iPad to anyone. CI scans the checkout, reachable commit contents and PNG structure. Review screenshots manually for visible personal information.

四位数字只帮助你核对接线的 iPad，不写入偏好设置。请亲自确认是同一设备。请求断开后，应用检查随航列表连续两次为空且上次显示器已离线。交出 iPad 前请确认画面消失。自动检查涵盖工作区、可达提交内容及 PNG 结构，图片中可见的隐私信息仍需人工复核。
