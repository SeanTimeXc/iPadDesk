# iPadDesk

**English** · [简体中文](README.zh-CN.md) · [Setup & troubleshooting](docs/guide.md) · [Changelog](CHANGELOG.md)

![iPadDesk extends a single landscape from a Mac display to an iPad](docs/ipaddesk.svg)

[![macOS build and tests](https://github.com/SeanTimeXc/iPadDesk/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/SeanTimeXc/iPadDesk/actions/workflows/ci.yml)
[MIT](LICENSE) · macOS 13+ · English & 简体中文

**Plug in your iPad to extend your Mac desktop. Pause when you want to use iPad apps with the same keyboard and mouse.**

iPadDesk lives in the macOS menu bar. Pair one iPad once, and the app tries to restore [Apple Sidecar](https://support.apple.com/en-us/102597) when you connect the USB cable, launch the app or wake the Mac. Your pause choice survives a wake, a cable change and a restart.

> **Early release · 0.1.1** — iPadDesk uses Apple's private SidecarCore framework. A macOS update can break it. Verify that Sidecar works manually before installing. Keep a regular Mac display available for setup.

## Get started

You need a Mac running macOS 13 or later, a Sidecar-compatible iPad and a USB data cable. Sign in to the same Apple Account on both devices and trust the Mac on your iPad.

**[Download iPadDesk 0.1.1 for Mac](https://github.com/SeanTimeXc/iPadDesk/releases/download/v0.1.1/iPadDesk-0.1.1-universal.dmg)** · Universal DMG for Apple silicon and Intel · [SHA-256](https://github.com/SeanTimeXc/iPadDesk/releases/download/v0.1.1/iPadDesk-0.1.1-universal.dmg.sha256) · [Release notes](https://github.com/SeanTimeXc/iPadDesk/releases/tag/v0.1.1)

Open the DMG and drag **iPadDesk** to **Applications**. Eject the image, then launch the installed app. Look for **iPad** in the menu bar. No compiler is needed.

### If macOS blocks the first launch

This preview has an ad hoc signature and no Apple notarization. If **iPad** is already in the menu bar, continue to pairing.

> Only proceed if the alert concerns verification, you [checked the download](docs/guide.md#verify-the-download) and you trust its source. Stop if macOS reports malware, damage or a risk of harm to your Mac.

1. Dismiss the verification alert with **Done** or **OK**.
2. Open **System Settings → Privacy & Security** and scroll to **Security**.
3. Find **iPadDesk**, click **Open Anyway**, authenticate if prompted and confirm **Open**. Keep the Mac’s security settings enabled.

![Illustrated steps showing Done, then Open Anyway next to iPadDesk](docs/images/first-open.en.png)

[Can’t find the button?](docs/guide.md#if-macos-blocks-the-first-launch) · [Apple’s screenshots and guidance](https://support.apple.com/en-us/102445)

<details>
<summary>Build from source instead</summary>

The app builds with Apple's Command Line Tools. If needed, install them with `xcode-select --install` first.

```sh
git clone https://github.com/SeanTimeXc/iPadDesk.git
cd iPadDesk
make install
open "$HOME/Applications/iPadDesk.app"
```

`make install` tests, builds, signs locally and copies the app to your user Applications folder. It stops if a copy is already there. No administrator access or package manager is required.

</details>

### Pair your iPad

1. Connect **one** unlocked iPad via USB. In **System Settings → Displays**, select it and choose **Extended Display**. Check that the Mac desktop appears on that iPad.
2. Choose **iPad → Pair This iPad…** on the Mac. Check the name and enter the four digits shown on the **wired iPad**, then click **Pair**. Cancel if the digits appear elsewhere.
3. Optionally enable **Open at Login**. Leave the app running to handle USB and wake events.

[See pairing screenshots](docs/guide.md#first-connection) · [See pause and resume screenshots](docs/guide.md#switching-modes)

## At your desk

| You want to… | What to do |
| --- | --- |
| Use a second screen | Connect the paired iPad by USB. If it stays disconnected, unlock it and choose **Resume Auto-Extend**. |
| Control iPad apps from the Mac | Choose **Pause for Universal Control…**. In Displays, select the iPad under **Link Keyboard and Mouse**. |
| Keep the app from reclaiming the screen | Leave it paused. The menu bar shows **iPad ‖**. Only **Resume Auto-Extend** clears the pause. |
| End a session | After unplugging in automatic mode or choosing Pause, iPadDesk checks twice. If Sidecar may still be active, disconnect in **Control Center → Screen Mirroring** and confirm the desktop disappears. |

Switching away from Sidecar in macOS while the Mac is awake and USB is connected can also pause the app. Unexpected connection loss looks similar. [Read how to recover, update or uninstall](docs/guide.md).

## Privacy and scope

- **Local pairing.** The app stores two SHA-256 device digests and a pause flag in your user preferences. It includes no analytics, network client, bundled third-party library or updater.
- **Explicit controls.** Login startup is optional. iPadDesk leaves your system-wide Universal Control settings alone. macOS handles the display stream.
- **One paired iPad.** The cable triggers automation. It does not guarantee the display stream stays wired. There is no headless boot or login-screen support.

## Development

`make check` runs state and simulated session tests, checks both menu translations, builds the app and verifies the local signature. No iPad is needed for these checks. CI does not test real Sidecar hardware.

[Contributing](CONTRIBUTING.md) · [How it works](docs/architecture.md) · [Report a bug](https://github.com/SeanTimeXc/iPadDesk/issues/new/choose) · [Security](SECURITY.md)

## Credits and license

The USB workflow was inspired by [AutoSidecar](https://github.com/koonweee/auto-ipad-sidecar). [SidecarLauncher](https://github.com/Ocasio-J/SidecarLauncher) is useful background on Sidecar automation. iPadDesk builds independently with Apple frameworks. This community project is unaffiliated with Apple.

[MIT](LICENSE) © 2026 SeanTimeXc
