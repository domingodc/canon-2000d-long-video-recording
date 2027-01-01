# Credits and changes / Créditos y cambios

| Part | Author | License |
|---|---|---|
| [Magic Lantern](https://github.com/reticulatedpines/magiclantern_simplified), commit `142472e95054d73640f50789ac0fd66325499d82` | Magic Lantern team: Trammell Hudson, a1ex, g3gg0, names_are_hard and many others | GPL v2, with some components under their own licenses (see its source) |
| [2000D port, firmware 1.2.1](https://github.com/TheoKoffem/canon-2000d-magiclantern), commit `feff065dc0334d8a824eb3c1ae821d5e9458bf20` | Theo Koffeman | Its repository states no license. Only its patch to Magic Lantern is reused here, as a derivative work of GPL v2 code |
| Long recording, index repair, temperature log, elapsed time, logo on screen, ROM backup fix | This repository, written with AI (Claude) | GPL v2 or later |

## Modified files (GPL v2, section 2a)

Each patch in `patches/` contains every change to Magic Lantern. On top of the 2000D port, these files were changed or added between 2026-12-31 and 2027-01-01:

- `src/movtweaks.c`: long recording
- `src/movfix.c`, `src/movfix-core.h` (new): index repair and temperature log
- `src/movfix.h` (new in v4.2): language of the messages
- `src/logo.c`, `src/logo.h` (new in v4.3), `src/focus.c`, `src/zebra.c`: logo on screen
- `src/bitrate.c`: elapsed time on screen
- `src/debug.c`, `platform/2000D.121/consts.h`: ROM backup reads the right region
- `platform/2000D.121/features.h`: enabled features for this build
- `platform/Makefile`: builds the new file
