# Benchmarks

All at 960x540 output. Lower ms is better. "Link" means memory link at 1200 MHz and GPU capped at 1600 MHz.
Unless noted, nobody is fighting and the camera stands still.

## Real play (final mod, link on, overlays off)

From the mod's own log, one sample per 10 seconds. Raw data is in `results/`, where `t_s` is seconds from the first sample.

| Session | Average | Lowest 10 s | Worst "slowest 1%" |
|---|---|---|---|
| 1, 4.5 min | 53 FPS (with menus) | 35 FPS | 64 ms |
| 2, castle and cannon-area fight, 4.8 min | about 50 FPS (without menus) | 40 FPS | 33 ms |

## Mod on and off (hidden display, FSR2 Balanced, link on)

| Place | Off | On | Note |
|---|---|---|---|
| Castle gate | 55.9 ms | 28.6 ms | on: overlays off. With overlays on: 30.0-30.5 ms |
| Candle-lit hall | 33.9 ms | 19.5 ms | slowest 1%: 24 ms |
| Clock tower, save room | 71.5 ms | 19.4 ms | slowest 1%: 35 ms |
| Walking in from the gate | - | 28.7 ms | slowest 1%: 34 ms |
| Beside 4 enemies that did not attack | - | 23-24 ms | slowest 1%: 28 ms |

## Castle gate, one tweak at a time (link off, FSR2 Performance unless noted)

| Change | Before | After |
|---|---|---|
| Shadow Cache on | 52.8 | 38.6 |
| Moon shadows off | 40.6 | 33.1 |
| Torch and lamp shadows off | 39.2 | 38.4 |
| All dynamic shadows off | 38.5 | 36.3 |
| FSR2 Performance to Ultra Performance | 37.9 | 34.9 |
| Lowest shadows and meshes, switched live | 38.5-39.5 | 38.5-40.8 (nothing) |
| Lowest shadows and meshes, from startup (Balanced, link on) | 31.5 | 28.6 |
| Cloth simulation off (Ultra Performance, moon shadows off) | 30.1 | 26.9 |
| Fog volumes off (Balanced, link on) | 26.8 | 25.3 |

## Clocks (gate, Ultra Performance, moon shadows off)

| Setting | Frame time | Temperature |
|---|---|---|
| Stock | 30.0 ms | |
| Link 1200 MHz + GPU 1600 MHz | 28.7 ms | 78 C |
| Power limit 20 W to 25 W | 29.3 ms | 89 C |
| Both | 28.6 ms | 90 C |

## Not comparable

`results/bench-title.json` and `results/bench-castle-gate.json` were recorded with a live preview window open. Its video
player used 12-21% of the GPU and added about 11 ms per frame at the gate. They still show which tweaks matter, but not the real frame rate.

The best test-command result was 25.4 ms (39 FPS) at the gate. The finished mod reached 28.6 ms there. The rest of
the gap was not explained.