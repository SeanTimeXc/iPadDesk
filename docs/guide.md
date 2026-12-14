# Using iPadDesk

[Home](../README.md) · [简体中文](guide.zh-CN.md)

[Install](guide.md#install-ipaddesk) · [First launch](guide.md#if-macos-blocks-the-first-launch) · [Pair](guide.md#first-connection) · [Switch modes](guide.md#switching-modes) · [Troubleshoot](guide.md#troubleshooting)

## Verify the download

Download the [DMG](https://github.com/SeanTimeXc/iPadDesk/releases/download/v0.1.1/iPadDesk-0.1.1-universal.dmg) and its [checksum](https://github.com/SeanTimeXc/iPadDesk/releases/download/v0.1.1/iPadDesk-0.1.1-universal.dmg.sha256) from the [official release](https://github.com/SeanTimeXc/iPadDesk/releases/tag/v0.1.1). To check the copy in your Downloads folder, run the following in Terminal.

```sh
cd ~/Downloads && shasum -a 256 -c iPadDesk-0.1.1-universal.dmg.sha256
```

Expect `iPadDesk-0.1.1-universal.dmg: OK`. If verification fails, stop and check the file names and source. The checksum confirms the file matches the published bytes. It cannot establish the developer’s identity. The app is ad hoc signed and has no Apple notarization.

## Install iPadDesk

Open the [universal DMG](https://github.com/SeanTimeXc/iPadDesk/releases/download/v0.1.1/iPadDesk-0.1.1-universal.dmg) and drag **iPadDesk** onto **Applications**. Wait for the copy to finish, eject **iPadDesk** in the Finder sidebar, then double-click **iPadDesk** in **Applications**. You do not need Xcode.

![Installation diagram showing the drag from iPadDesk to Applications, then eject and open](images/install.en.png)

## If macOS blocks the first launch

If **iPad** appears in the Mac menu bar, skip to [First connection](guide.md#first-connection). The app has no main window.

> [!WARNING]
> Only consider these steps for the **unverified developer or missing notarization** alert, after checking the download and deciding you trust it. If macOS detects malware, says the app will damage your computer or reports a damaged app, stop. Do not open it. Leave system security settings in place.

1. Dismiss the verification alert with **Done** or **OK**.
2. Go to **Apple menu → System Settings → Privacy & Security**. Scroll down to **Security**.
3. Find the message that names **iPadDesk**. Click **Open Anyway** next to it. If prompted, authenticate on your Mac, check the app name again and confirm **Open**. This exception applies to that app.

![First launch diagram showing Done, then Open Anyway on the iPadDesk row in Privacy & Security](images/first-open.en.png)

**No Open Anyway button?** It normally appears for [about an hour after the attempt](https://support.apple.com/en-gb/guide/mac-help/mh40617/mac). Try opening the installed copy once more, then revisit Privacy & Security. On a managed Mac, the option may be unavailable. Ask your administrator if so. [Compare with Apple’s screenshots](https://support.apple.com/en-us/102445).

## First connection

### Start Sidecar in Displays

1. Check [Apple’s Sidecar requirements](https://support.apple.com/en-us/102597). Sign in to the same Apple Account with two-factor authentication on both devices. Connect **one unlocked iPad** using a USB data cable. Accept the trust prompt only for a Mac you trust.
2. Open **System Settings → Displays**. If the iPad is already listed for keyboard and mouse sharing, select it and switch **Use as** to **Extend or Mirror Display**. If it is missing, click **Add Display (+)** and choose it under the extension or mirroring section.
3. Select **Extended Display** if needed. Drag a Mac window onto the iPad. You should be able to move the window between the two displays without duplicating the desktop.

![Displays diagram showing the switch from keyboard and mouse sharing to an extended display](images/displays.en.png)

### Pair the iPad once

Choose **iPad → Pair This iPad…** on the Mac. Check the name and enter the four digits shown on the **wired iPad**, then click **Pair**. Cancel if the digits appear elsewhere.

The digits are temporary and never saved. USB and Sidecar use separate identifiers. Check the physical iPad because the app cannot verify that match by itself. Mirroring, multiple wired iPads, an incorrect entry or a device change stops pairing. Start again for a new code. The app remembers the device across USB ports, wake and reconnects. Existing public v0.1.0 pairings carry over.

| Choose **Pair This iPad…** | Enter the digits from the wired iPad |
| --- | --- |
| ![Menu before pairing with Pair This iPad highlighted](images/pair.en.png) | ![Confirmation dialog with the sample name Demo iPad and the code field highlighted](images/confirm.en.png) |

The top menu row should read **Using iPad as an extended display**. To test automatic reconnection, leave iPadDesk running, unplug the cable, wait for the session to end, then reconnect the unlocked iPad. If the app is paused, choose **Resume Auto-Extend**.

**Open at Login** is optional. A check mark means it is enabled. If the menu says **Allow in Login Items…**, follow it to **System Settings → General → Login Items** and review the entry for iPadDesk. Startup happens after sign-in.

*The installation and macOS settings images are diagrams. The annotated app screenshots use the v0.1.1 menu and dialog with a simulated device named Demo iPad. Wording and layout may vary by macOS version.*

## Switching modes

| Use the keyboard and mouse with iPad apps | Return to an extended desktop |
| --- | --- |
| ![Connected menu with Pause for Universal Control highlighted](images/extended.en.png) | ![Paused menu with Resume Auto-Extend highlighted](images/paused.en.png) |
| Choose **Pause for Universal Control…**. When Displays opens, select the iPad under **Link Keyboard and Mouse**. | Reconnect the unlocked iPad by USB. Click **iPad ‖ → Resume Auto-Extend**. Look for a Mac window on the iPad. |

**iPad ‖** means automatic connection is paused. Reconnecting the cable, waking the Mac or relaunching the app keeps it paused until you resume. Disconnecting Sidecar in macOS while the Mac is awake and the cable is attached can also trigger a pause.

After unplugging in automatic mode or choosing Pause, iPadDesk checks twice. If Sidecar may still be active, disconnect in **Control Center → Screen Mirroring** and confirm the desktop disappears.

### Other menu items

| Menu item | What it does |
| --- | --- |
| **Open Displays Settings…** | Opens the macOS display controls without changing the saved mode. |
| **Forget iPad and Remove Login Item** | Removes the login item and local pairing, then quits. A running Sidecar session may remain open. |
| **Quit iPadDesk** | Stops automation until next launch. Keeps preferences and the login item. |

**If your pointer keeps connecting on its own**, see [Apple's Universal Control guide](https://support.apple.com/en-us/102459). In **Displays → Advanced**, keep keyboard and pointer sharing enabled, but consider turning off automatic reconnection and pushing through the edge. This affects other nearby Macs and iPads too. iPadDesk does not change these switches.

## Troubleshooting

| Symptom | First check |
| --- | --- |
| Pairing is unavailable | Confirm that the iPad shows a Mac window. Disconnect extra iPads. A charge-only cable cannot trigger pairing. |
| The menu shows **iPad ‖** | Choose **Resume Auto-Extend**. An unexpected drop while USB is present can look like an intentional disconnect. |
| Nothing happens after wake | Unlock the iPad and Mac, wait briefly, then resume. If another Sidecar device is connected, disconnect it first. |
| The iPad mirrors the Mac | Set the iPad to **Extended Display** manually. iPadDesk only tries to detach a mirror follower it can identify. |
| The desktop remains visible after unplugging | In Control Center → Screen Mirroring, deselect the iPad. Confirm the desktop disappears before handing the device to anyone. |
| The interface is unavailable after a macOS update | Quit iPadDesk and test Sidecar directly. If native Sidecar works, report the OS versions and symptoms without device identifiers. |
| The paired iPad was replaced | Forget it, reopen the app and repeat the first connection steps. |

## Update or remove

**DMG installation.** Quit iPadDesk, move the old app aside, then drag the new copy into the same Applications folder. Eject the image and open the installed app. Keep just one active copy and confirm the login setting.

**Source installation.** Quit iPadDesk, move the old copy out of `~/Applications` in Finder, then run the following in your checkout.

```sh
git pull --ff-only
make clean
make install
open "$HOME/Applications/iPadDesk.app"
```

Keep the old copy until you verify the new one. To uninstall, choose **Forget iPad and Remove Login Item**, then move the installed app from `/Applications` (DMG) or `~/Applications` (source) to the Trash. If the app cannot open, remove its login item in System Settings and clear only its preferences with `defaults delete io.github.SeanTimeXc.iPadDesk` while it is stopped. The source checkout is separate.

## Hardware test checklist

Use an ordinary desktop session and a non-sensitive test window. Confirm that the intended iPad alone receives it. Test unplug/replug, display sleep, Mac sleep, a login with startup enabled, and a pause that survives both wake and relaunch. Resume and repeat the test with a different iPad connected. The other device should stay untouched. Record OS versions, connection type and results without names or serial numbers.
