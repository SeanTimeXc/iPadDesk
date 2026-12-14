# Security and privacy · 安全与隐私

## Reporting privately · 私下反馈

If the repository's [Security tab](https://github.com/SeanTimeXc/iPadDesk/security) offers **Report a vulnerability**, use that private form. Otherwise, open a public issue asking the maintainer for a private contact channel. Leave the technical details out of the public request. Do not include Apple Account details, device names, serial numbers, pairing digests, preferences or unredacted logs.

如果仓库的 [Security 页面](https://github.com/SeanTimeXc/iPadDesk/security) 提供 **Report a vulnerability**，请通过该私密表单反馈。否则请先开一个仅请求私密联系方式的 Issue，公开内容中不要包含问题细节。请勿上传 Apple 账户、设备名称、序列号、配对摘要、偏好文件或未脱敏的日志。

## What to review · 审查范围

- **Pairing.** A USB serial and a Sidecar identifier are read in memory. The device name appears in the confirmation dialog. The app saves two domain-separated SHA-256 digests and a pause flag in local preferences. Digests are persistent identifiers. Treat them as private.
- **Authority.** The app runs as the current user. It asks the system to connect or disconnect Sidecar and can change the paired iPad's mirroring relationship for the session. Login startup is opt-in. No root access, Accessibility or Screen Recording permission is requested by the app.
- **Transport.** macOS controls the connection and may use Wi-Fi. Verify the session ended before moving the iPad out of sight. A cable event is not proof of disconnection.
- **Build.** This release provides source. A local ad hoc signature checks bundle integrity and does not verify a developer identity. Review changes before building. Keep macOS security protections enabled.

- **配对。** USB 序列号与随航标识仅在内存中读取，设备名用于确认弹窗。应用在本机偏好中保存两个按用途区分的 SHA-256 摘要和暂停状态。摘要可用于持续识别设备，请不要对外分享。
- **权限。** 程序以当前用户身份运行，可请求连接、断开随航，或在当前会话中解除目标 iPad 的镜像关系。登录启动由用户选择。应用不申请管理员、辅助功能或录屏权限。
- **传输。** macOS 管理画面传输，可能使用 Wi-Fi。拿走 iPad 前请确认随航已经结束。仅凭拔线无法确认断开。
- **构建。** 本版本发布源码。本机临时签名可检查应用包完整性，无法验证开发者身份。请在构建前审阅改动，保持 macOS 的安全防护开启。
