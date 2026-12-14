# Using iPadDesk

[Home](../README.md) · [简体中文](guide.zh-CN.md)

## Verify the download

Download the [DMG](https://github.com/SeanTimeXc/iPadDesk/releases/download/v0.1.0/iPadDesk-0.1.0-universal.dmg) and its [checksum](https://github.com/SeanTimeXc/iPadDesk/releases/download/v0.1.0/iPadDesk-0.1.0-universal.dmg.sha256) from the [official release](https://github.com/SeanTimeXc/iPadDesk/releases/tag/v0.1.0). To check the copy in your Downloads folder, run the following in Terminal.

```sh
cd ~/Downloads && shasum -a 256 -c iPadDesk-0.1.0-universal.dmg.sha256
```

Expect `iPadDesk-0.1.0-universal.dmg: OK`. If verification fails, stop and check the file names and source. The checksum confirms the file matches the published bytes. It cannot establish the developer’s identity. The app is ad hoc signed and has no Apple notarization. If macOS blocks it, [read Apple’s guidance](https://support.apple.com/en-us/102445). Keep system protections enabled.

## First connection

1. Verify [Apple's Sidecar requirements](https://support.apple.com/en-us/102597). Use a USB data cable. Keep the iPad unlocked and accept the trust prompt only for a Mac you trust.
2. Start Sidecar manually in **System Settings → Displays → Add Display (+)**. Under the display extension or mirroring section, choose your iPad. Select **Extended Display** and drag a window onto it.
3. Start iPadDesk. The menu bar item is labeled **iPad**. There is no main window. If you cannot find the menu, open the app again in Finder.
4. Leave only one iPad on USB and one active Sidecar display. Click **Pair This iPad…** and check that the named device is both on the cable and showing your desktop. Cancel if they differ. The app can see the two identities but cannot prove they refer to the same physical device.
5. If you want automatic startup, select **Open at Login**. Check **System Settings → General → Login Items** if macOS requests approval. It runs after you sign in. Keep your normal Mac login and disk encryption settings.

## Switching modes

| Menu item | Result |
| --- | --- |
| **Pause for Universal Control…** | Saves the pause, requests a Sidecar disconnect and opens Displays. Select the iPad under **Link Keyboard and Mouse** yourself. |
| **Resume Auto-Extend** | Clears the pause. With the paired iPad on USB, starts a new connection attempt. |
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
