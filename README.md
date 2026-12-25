# PS2 on Fire TV

A Fire TV build of [Play!](https://github.com/jpd002/Play-) (BSD licence), compiled for the 32-bit
ARM apps Fire TV sticks run. No PS2 BIOS needed. Use game images dumped from discs you own.

## 1. Check the stick
Settings > My Fire TV > About.

- **Fire OS** (6, 7, 8): sideloading works.
- **Vega OS** (4K Select, 2026 HD, 4K 3rd gen): not Android, so this app cannot be installed.

## 2. Turn on debugging
In About, press OK on the device name 7 times. Then Developer Options > ADB Debugging: On.
The IP address is under About > Network.

## 3. Install from a computer with adb, on the same Wi-Fi
Build `ps2-firetv.apk` first (see Build).

    ./install.sh 192.168.1.50 "/path/to/game.iso"

Accept the prompt on the TV. Formats: iso, chd, cso, cue+bin, elf. In the app, use the menu's
folder option > Rescan. chd is the smallest; sticks have little storage.

## 4. Settings
Set the Fire TV display to 1080p 60Hz, not 4K. In Play! > Emulator Settings:

| Setting | Start with | Then try |
|---|---|---|
| Resolution Factor | 1x | 2x (close to 1080p) if the game runs at full speed |
| PS2 CPU Speed | 100% | 75%, then 60%, if a heavy game is slow (may cause glitches) |
| GS Handler | OpenGL | Vulkan |
| Frame counter | On | Off once tuned |
| Resize to Widescreen | Off | On (stretches 4:3) |

## Controls
Xbox controller (pair in Settings > Controllers & Bluetooth Devices):

| Xbox | PS2 | | Xbox | PS2 |
|---|---|---|---|---|
| A | Cross | | LB / RB | L1 / R1 |
| B | Circle | | LT / RT | L2 / R2 |
| X | Square | | Click sticks | L3 / R3 |
| Y | Triangle | | Menu | Start |
| D-pad, sticks | same | | View | Select |

Click both sticks together, or press Back on the remote, for the menu (save state, settings, exit).

Remote: OK = Cross, Play/Pause = Start, Rewind = Square, Fast Forward = Circle.

## Build
On Linux with git, curl, unzip and JDK 17 or newer:

    ./build.sh

It downloads the Android SDK and the original Play! source, applies `patches/`, and creates
`ps2-firetv.apk`. The first run also creates `firetv.keystore`. Keep that file private and backed
up: updates must be signed with the same key.

## Status
Not yet tested on a real Fire TV. Large 3D games such as GTA San Andreas are not expected to
reach a playable speed on a Fire TV stick.

## Licence
Play! is by Jean-Philip Desjardins and contributors, see `LICENSE-Play.txt`.
