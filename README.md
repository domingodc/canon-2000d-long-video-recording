# Canon EOS 2000D / Rebel T7: record video longer than 12 and 30 minutes

**[Leer en español](README.es.md)**

Experimental Magic Lantern build for the **Canon EOS 2000D (Rebel T7, Kiss X90, 1500D), firmware 1.2.1 only**. It lets the camera keep recording **one continuous video file** past Canon's two limits:

- the 4 GB file limit, which stops Full HD video after about 11–12 minutes
- the 29 minutes 59 seconds limit

Canon's firmware is not rewritten. The program loads from the SD card each time the camera starts, and you can undo it (see [Uninstall](#uninstall)).

> [!WARNING]
> **This can damage your camera. There is no warranty, and you use it at your own risk.**
> It has been tested on a single camera. Do not use it on firmware 1.3.0 or any version other than 1.2.1. Do not use it for a recording you cannot repeat until you have tested it on your own camera.

## What has been tested

| Test, Full HD at 25 fps | Result |
|---|---|
| One file of 43 min 39 s, 14.9 GB (earlier version, v3) | Works. Stopped by hand, every frame readable after the repair |
| One file of 21 minutes (v4.1) | Works. The camera repaired the file itself, no read errors |
| One file of 2 h 42 min, 55.6 GB (v4.1) | Works. The camera repaired the file itself in under 5 seconds. Only the header and index were checked, not every frame |
| A short recording (v4.3) | Works. The recording code is the same as in v4.1 |
| 8 hours | **Not tested on a camera**, only simulated on a computer |
| Other frame rates, other cards | Not tested |

In the 2 h 42 min recording, the temperature shown by Magic Lantern went from 13 °C to 43 °C in the first hour and then stayed almost level, with a maximum of 45 °C. In a warmer place it will get hotter.

## What you need

- A Canon 2000D / Rebel T7 / 1500D with firmware **1.2.1** (menu → *Firmware ver.*).
  - Older version: update to 1.2.1 with [Canon's official file](https://asia.canon/en/support/0400932902).
  - Version 1.3.0: stop here. This build will not work, and you should not try to go back to 1.2.1.
- An SD card formatted as **exFAT**. On a FAT32 card the camera still stops at 4 GB. Tested with one 256 GB card.
- A USB cable and a computer with [MLinstall](https://github.com/petabyt/mlinstall).
- For more than about 90 minutes, a mains adapter for the camera (DR-E10 type DC coupler).

Full HD takes about 20 GB per hour.

## Install

1. **Copy everything you want to keep from the SD card.** The next step erases it.
2. Format the card as **exFAT** on the computer, with the name `EOS_DIGITAL`.
3. In MLinstall, **Card** tab: under *Card Boot Flags*, press **Enable**.
4. Take the card out of the computer. Connect the camera by USB **without the card**, switch it on, and in the **USB** tab press **Enable Custom Boot**. This changes one setting inside the camera.
5. Download one version:
   - [v4.3](https://github.com/domingodc/canon-2000d-long-video-recording/raw/main/download/canon-2000d-long-video-v4.3.zip) (recommended): messages in English or Spanish, and a logo on the screen that you can change or remove. Only tested with a short recording.
   - [v4.1](https://github.com/domingodc/canon-2000d-long-video-recording/raw/main/download/canon-2000d-long-video-v4.1.zip): the version used for the longest test. Messages only in Spanish, no logo.

   Extract it to the root of the card, so that `autoexec.bin` and the `ML` folder are at the top level.
6. Eject the card safely, put it in the camera and switch it on.

In movie mode you should briefly see `Grabacion larga: 8 h` ("long recording: 8 h"). In v4.3 you can [change the language](#change-the-language-of-the-messages).

If the camera freezes, take the battery out. Without the card, it starts as a normal Canon.

Step 3 was done with our own script on the test camera. MLinstall says it supports exFAT, but we have not tried that step with it.

> Formatting the card in the camera can remove Magic Lantern. If that happens, repeat steps 3, 5 and 6.

## Use

1. Record as usual. The elapsed time is shown in red at the top of the screen.
2. Press the record button to stop.
3. **Wait for `Video arreglado. Ya puedes apagar`** (in English, `Video fixed. You can turn off now`) before switching off. Files over 4 GB need their index repaired, and the camera does it at this point.

Start with a test of 1 minute, then one of 20 minutes, then a longer one. Stay near the camera: we stop if it reaches 55 °C or Canon's temperature warning appears. That 55 °C is our own cautious figure, not Canon's.

The longest time allowed depends on the frame rate: 8 h at 24 or 25 fps, 6 h at 30, 4 h at 50 and 3 h at 60. The card may fill up before that.

### Change the language of the messages

In **v4.3**, the messages of this project can be shown in Spanish or English. They start in Spanish. To change them:

1. In movie mode, press the trash button to open the Magic Lantern menu.
2. Go to *Movie* → *Movie Tweaks* → **Idioma / Language**.
3. Choose **English** or **Espanol**.

This also changes the column titles of the temperature log. It does not change Canon's menus or the rest of Magic Lantern, which is in English. In v4.1 the messages are only in Spanish.

| Spanish | English (v4.3) | Meaning |
|---|---|---|
| `Grabacion larga: 8 h` | `Long recording: 8 h` | Long recording is on, up to 8 hours |
| `Grabacion larga: ERROR` | `Long recording: ERROR` | Canon's limits could not be changed. Do not count on long recording |
| `Arreglando el video (1/2)` `No apagues la camara` | `Fixing the video (1/2)` `Do not turn off the camera` | Repairing the video |
| `Video arreglado. Ya puedes apagar` | `Video fixed. You can turn off now` | Repaired |
| `Video sin arreglar: usa Fix long videos` | `Video not fixed: use Fix long videos` | Not repaired. Use *Fix long videos* in the menu |
| `No se pudo arreglar` | `Could not fix the video` | Use the computer tool below |

### The logo on the screen

v4.3 shows a small logo at the bottom right of the movie screen. Its dot is white when the camera is not recording and blinks red while it records. **It is not recorded in the video.**

![Simulated screen with the logo at the bottom right](logo/screen-preview.png)

*Simulated image, not a photo of the camera.*

- **Remove it**: in the Magic Lantern menu, turn off *Overlay* → *Logo*, or delete `ML/data/LOGO.BMP` from the card.
- **Use your own**: replace `ML/data/LOGO.BMP`. It must be an uncompressed 8-bit BMP of up to 230 × 54 pixels, using the camera's colors. With Python and Pillow installed, these programs from the [logo](logo/) folder create it:
  - `python3 logo.py picture.png LOGO.BMP`: a logo without the dot.
  - `python3 logo-dot.py idle.png recording.png LOGO.BMP`: a logo with the dot, from two pictures.

### Options

Press the trash button to open the Magic Lantern menu, then go to *Movie* → *Movie Tweaks*:

- **Long recording**: maximum hours, or off.
- **Auto-fix long videos**: repair after recording.
- **Fix long videos**: repair every video over 4 GB in the current folder.
- **Temperature log**: saves a `.CSV` file next to each video with the time, temperature and memory use.
- **Idioma / Language** (v4.3): language of the messages.

## If a long video does not play

This happens if the camera was switched off before the repair. Copy the video to the computer, then:

- **Windows**: open the `tools` folder from the zip and double-click `FIX-VIDEO.cmd`.
- **macOS or Linux**: `python3 tools/fix-long-video.py INPUT.MOV OUTPUT.MOV`

Both read the original and write a new copy, so you need free space for it.

## Uninstall

1. Connect the camera by USB without the card and press **Disable Custom Boot** in MLinstall.
2. Format the card.

## How it works

Everything is changed in RAM while the camera is running. For Canon firmware 1.2.1, the patch:

- raises the 64-bit file size limit, only if the card is exFAT
- replaces the 29:59 constant
- enlarges the frame index, which Canon sizes for 30 minutes, and packs it so that the video buffer keeps enough room
- after recording, writes a corrected index with 64-bit positions, because Canon stores them in 32 bits

The main code is in `src/movtweaks.c`, `src/movfix.c` and `src/movfix-core.h` inside the [patch](patches/).

## Build from source

Complete source code: [v4.3](https://github.com/domingodc/canon-2000d-long-video-recording/raw/main/download/magiclantern-2000D-long-video-v4.3-source.tar.xz), [v4.1](https://github.com/domingodc/canon-2000d-long-video-recording/raw/main/download/magiclantern-2000D-long-video-v4.1-source.tar.xz). Version 4.2 is also in the [download](download/) folder; it was never tested on a camera.

`./build.sh` downloads Magic Lantern at the exact commit, applies the v4.3 patch and builds it. The logo is not part of the build: copy `logo/LOGO.BMP` to `ML/data/`. Use `./build.sh 4.1` for v4.1. With `arm-none-eabi-gcc` 13.2.1, the resulting `autoexec.bin` matches the published one except for the build date and the checksum.

## Credits and license

Based on [Magic Lantern](https://www.magiclantern.fm/) ([magiclantern_simplified](https://github.com/reticulatedpines/magiclantern_simplified)) and on the [2000D port by Theo Koffeman](https://github.com/TheoKoffem/canon-2000d-magiclantern). See [CREDITS.md](CREDITS.md).

License: [GNU GPL version 2](LICENSE). Most of the long-recording code and this documentation were written with AI (Claude).

This is an unofficial project, not affiliated with or endorsed by Canon or the Magic Lantern team. Please do not report problems with this build to them. No Canon firmware is included, and please do not upload any here.
