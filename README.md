<div align="center">

# SYDZramS

**Set Your Desired Zram Size**

Magisk module to resize Zram from the action button, no terminal needed.

![Magisk](https://img.shields.io/badge/Magisk-v28%2B-00AF9C?style=flat-square&logo=magisk&logoColor=white)
![Android](https://img.shields.io/badge/Android-root-3DDC84?style=flat-square&logo=android&logoColor=white)
![Shell](https://img.shields.io/badge/Shell-script-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
![Version](https://img.shields.io/badge/version-1-blue?style=flat-square)

</div>

---

## Overview

I made this module for my **Oukitel WP6**, because the stock Zram size was not what I wanted and other modules were not what i was looking for..
It should work on other devices too, as long as they use `/dev/block/zram0` as swap.

- Zram size picked with the volume keys
- Steps of 0.5 GB
- Size applied again at every boot
- Capped to the device's total RAM
- Size `0` disables Zram

![Screenshot of module's interactive menu](assets/SYDZramS_cut.jpg)

---

## Requirements

- Rooted device
- Magisk v28.0 or newer (needed for the module action button)
- KernelSU / APatch should work too, not tested
- Kernel with Zram support (`/dev/block/zram0`)

---

## Installation

1. Download the zip from the [Releases](https://github.com/Rovarcore/SYDZRamS/releases) page
2. Magisk → Modules → Install from storage
3. Select the zip
4. Reboot

If you use GitHub's "Download ZIP", make sure `module.prop` is in the root of the archive and not inside a subfolder.

---

## Usage

1. Magisk → Modules → **SYDZramS** → action button
2. Pick the size with the volume keys:

| Key | Action |
|---|---|
| Volume Down | +0.5 GB |
| Volume Up | Confirm |

3. Confirmation screen:
   - Volume Up again → size saved
   - Volume Down → abort
4. Reboot to apply

Notes:
- No key pressed for 20 seconds → the script exits without saving
- Going over the total RAM resets the value to 0
- 0 means Zram is turned off at next boot

Example: 3 GB = Volume Down x6, Volume Up to choose, Volume Up to confirm, reboot.

---

## How it works

### action.sh
- Reads the total RAM from `/proc/meminfo`
- Reads the volume key inputs
- Saves the chosen size (GB) in `desired_zram_size_GB.txt` inside the module folder

### service.sh
- Waits for `sys.boot_completed=1`, plus 2 seconds for OEM scripts
- Converts the saved size from GB to bytes
- `swapoff` on `/dev/block/zram0`
- If size is not 0: reset zram0, write the new `disksize`, `mkswap`, `swapon`

---

## Check

```sh
su
cat /proc/swaps
cat /sys/block/zram0/disksize
```

`/proc/swaps` shows the size in KB, `disksize` shows it in bytes.

You can check it also looking at swap size in

```
top
```
or
```
htop
```
---

## Troubleshooting

Logs:

```
/data/local/tmp/SYDZramS-service.log
/data/local/tmp/   (action script log)
```

| Problem | Likely cause |
|---|---|
| No action button | Magisk older than v28 or you have to do the first reboot aftermodule installation |
| Size not applied | `awk` missing from your magisk's busybox, or the ROM sets Zram again after the module |
| No `zram0` | No Zram support in the kernel, or a different device name |

---

## Compatibility

| Device | Status |
|---|---|
| Oukitel WP6 | Tested |
| Huawei P8 Lite 2015 | Tested |
| Other devices with `/dev/block/zram0` | Should work, not tested |

Tried it on a different device? Feel free to open an issue and let me know if it works, so I can add it to the list.

---

## Uninstall

Magisk → Modules → Remove → Reboot.
After reboot the ROM's default Zram configuration will be back.

---

## License

See [LICENSE](LICENSE).

---

<div align="center">

For bugs or technical questions, feel free to open an [issue](https://github.com/Rovarcore/SYDZRamS/issues).

Use at your own risk.

</div>
