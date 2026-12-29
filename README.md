# RE4 Remake low-spec mod

Makes Resident Evil 4 (2023) playable on a laptop with integrated graphics, under Linux and Bottles.
A REFramework Lua script switches off costly rendering work that the options menu can't reach. A small
launcher helper speeds up the memory link while the game runs.

## Result

Ryzen 7 5700U, Vega 8, 960x540 output, FSR2 Balanced:

| Place | Before | After |
|---|---|---|
| Real play: castle, including the cannon-area fight | not measured | **about 50 FPS average, lowest 10 s 40 FPS** |
| Castle gate, standing (heaviest view found) | 18 FPS | 35 FPS |
| Candle-lit hall | 29 FPS | 51 FPS |
| Clock tower, save room only | 14 FPS | 52 FPS |

"Before" means the mod switched off, with the other changes still in place. The open rooftop and the Ramon fight were not measured.
See [BENCHMARKS.md](docs/BENCHMARKS.md), [EXPERIMENTS.md](docs/EXPERIMENTS.md) (what worked and what failed)
and [HARDWARE.md](docs/HARDWARE.md).

## What the mod changes

| Tweak | Default |
|---|---|
| Cache static shadows | on |
| No sun or moon shadows | on |
| No cloth simulation (banners and skirts stop moving) | on |
| No local fog volumes | on |
| No shadows from torches and lamps | on |
| Lowest shadow quality and mesh detail | on, needs to be active from startup |
| No dynamic shadows at all | off |

**F8** switches everything off and on. **F9** benchmarks each tweak where you stand. **Insert** opens the
REFramework menu (Script Generated UI > Low Spec).

The mod writes average FPS and the slowest frames to `reframework/data/lowspec_frames.json` every 10 seconds.
The file starts over at each launch.

Known issue: a light flickered on one room's ceiling. The cause was not investigated.

## Install

1. Put REFramework's `dinput8.dll` next to `re4.exe` and add the DLL override `dinput8: n,b` to the bottle.
2. Copy `lowspec.lua` to `reframework/autorun/` in the game folder.
3. In the bottle's environment variables, set `VKD3D_CONFIG=no_staggered_submit,no_upload_hvv`.
4. Turn MangoHud and LatencyFleX off. Together they cost about 1.5 ms per frame at the gate.
5. In `local_config.ini`, set `AppUpScalingTypeFSR2=2` (Balanced).
6. Keep few save slots in use. A full list made the wait after the RE Engine logo much longer.

### Memory link helper (optional, 1.5-2 ms per frame)

`launcher/re4-clocks` holds the memory link at 1200 MHz and caps the GPU at 1600 MHz until the game closes. Its
clock values are specific to this laptop's chip, so check yours before using it.

    sed "s/@USER@/$USER/" launcher/49-re4-clocks.rules.in > /tmp/49-re4-clocks.rules
    pkexec bash -c "install -o root -g root -m 755 $PWD/launcher/re4-clocks /usr/local/bin/ &&
      install -o root -g polkitd -m 640 /tmp/49-re4-clocks.rules /etc/polkit-1/rules.d/"

Then start `pkexec /usr/local/bin/re4-clocks &` before the game. The rule lets one user run this one root-owned
file without a password. The helper takes no arguments and reads no user files.

## Undo

Delete `reframework/autorun/lowspec.lua` and reverse steps 3 to 5. Remove `/usr/local/bin/re4-clocks` and
`/etc/polkit-1/rules.d/49-re4-clocks.rules`. The mod never edits game files.

## Test tools

`tools/` holds the scripts that ran the game on a hidden display and measured it. Set your
paths in `tools/env.sh` first. They also need `tools/lab.lua` in the autorun folder. Remove it afterwards: it runs any Lua it is sent.