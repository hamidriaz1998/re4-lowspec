# What was tried

## Worked

- **Shadow Cache.** The biggest win. It was off in the original settings.
- **No moon shadows, no cloth simulation, no fog volumes.** Found by switching off one component type at a time.
- **Lowest shadow and mesh quality from startup.** Switching them live shows no gain, which hid this at first.
- **`no_staggered_submit` and `no_upload_hvv`** in VKD3D_CONFIG. About 1 ms each, close to the noise between runs.
- **Memory link at 1200 MHz.** Under load the firmware holds it at 800 MHz to stay within its power limit.
- **Fewer save slots** for a faster start. The menu was ready about 40 s after launch with one test save.

## Failed or dropped

- **Async compute off (`AsyncEnable=false`).** Looked like a 1 ms gain, but scene lighting broke: black castle, glowing Ashley.
- **Hiding `via.landscape.Foliage` objects.** The game never finished loading and stayed on a black screen.
- **Lower detail on characters.** Saved 1.4 ms in a test, but finding the characters every second cost more and caused stutter.
- **Global fog, bloom and other post effects off.** The game turns them back on, and the repeated switching probably caused
  sky flicker. Measured again later, bloom, motion blur, SSAO, SSR, light shafts and clouds save nothing here.
- **Hiding clutter.** Over 200 small props hidden, no gain. They were already culled.
- **Hiding distant enemies, or freezing cloth instead of disabling it.** No gain.
- **Raising the power limit to 25 W.** 0.7 ms for 11 C more, and nothing on top of the faster link.
- **`single_queue`.** No clear difference.
- **Changing FSR2 or render scale while the game runs.** Ignored until a restart.
- **1280x720 with FSR2 Performance.** Only slightly crisper than 540p Balanced and about 3 ms slower.

## Possible, not used

- **Hiding ivy** (merged scenery containing `sm14_522`) saves about 2 ms at the gate. The mod can only hide whole blocks, so it
  could leave invisible walls elsewhere.

## Measuring mistakes to avoid

- **Watching the test.** The live preview slowed the game by about 11 ms and skewed every early result.
- **Trusting a number without a screenshot.** That would have shipped the broken lighting. One benchmark also turned out
  to be the title screen.
- **Reading vkd3d's queue profile as GPU work.** It records when batches finish, including waiting. The kernel's per-process
  counters (`tools/gpu-clients.py`) show real GPU time.
- **Testing a tweak while the mod reapplies it.** An early Shadow Cache test was invalid for this reason.
- **Bash `local` variables in an EXIT trap.** They were gone when the root test helper cleaned up, so it wrote two stray files
  to `/`. `tools/power-helper.sh` has the fixed version.