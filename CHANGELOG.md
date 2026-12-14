# Changelog · 更新记录

## 0.1.1 · 2026-12-14

- Verify new pairings with four digits on the wired iPad. Existing public pairings stay in place.
- Recheck Sidecar and display status after unplugging or pausing. Warn when the result is uncertain.
- Scan source history and PNG metadata. Verify both draft files before publishing a protected release.

- 新配对需核对接线 iPad 上的四位数字，公开版已有配对继续有效。
- 拔线或暂停后复查随航和显示器状态，无法确认时提示手动检查。
- 增加历史与 PNG 元数据扫描，逐字节核对草稿附件后再发布。

## 0.1.0 · 2026-12-14

First public preview. The app targets macOS 13 or later. Private Sidecar APIs can change across OS versions.

- Install from the [universal DMG](https://github.com/SeanTimeXc/iPadDesk/releases/tag/v0.1.0) on Apple silicon or Intel. The preview is ad hoc signed and has no Apple notarization.
- Pair one iPad locally and request an extended display on USB attachment, launch or wake.
- Pause for Universal Control, resume explicitly and optionally open at login.
- Use English or Simplified Chinese menus. Build and run simulated tests without a connected iPad.

首次公开预览，目标系统为 macOS 13 及以上版本。随航私有接口可能随系统升级变化。

- 提供适用于 Apple 芯片和 Intel 的[通用 DMG 安装包](https://github.com/SeanTimeXc/iPadDesk/releases/tag/v0.1.0)，使用临时签名，未经 Apple 公证。
- 在本机确认配对一台 iPad，插线、启动或唤醒时尝试恢复扩展屏。
- 可暂停后手动切换到通用控制，主动恢复自动连接，或按需开启登录启动。
- 提供中英文菜单，无需接入 iPad 即可构建和运行模拟测试。
