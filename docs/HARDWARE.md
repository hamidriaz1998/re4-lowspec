# Hardware and software

| | |
|---|---|
| Laptop | Lenovo IdeaPad 1 15ALC7 (82R4) |
| Processor | AMD Ryzen 7 5700U, 8 cores, 16 threads, Zen 2 (Lucienne) |
| Graphics | Integrated Radeon, Vega 8, up to 1900 MHz, 2 GB reserved |
| Memory | 24 GB DDR4: 8 GB soldered + 16 GB stick at 2400 MT/s, so the link tops out at 1200 MHz |
| Power limits | 20 W sustained (the one it hits), 25 W burst, 100 C chip limit, 49 C surface limit |
| Screen | 1920x1080, 60 Hz |
| System | Omarchy (Arch), Linux 7.3.10, Hyprland 0.57.2 |
| Game runtime | Bottles 67.7 (Flatpak), ge-proton11-17, vkd3d-proton 3.1 |
| Graphics driver | Mesa 26.2.7 inside the Flatpak (26.3.1 on the host) |
| Mod loader | REFramework 1.5.9.1 |

## Behaviour under load

- The game is limited by the GPU and memory. Capping the GPU at 1600 MHz cost nothing; slowing the memory link to 400 MHz cost 15 ms.
- At stock the 20 W limit holds the memory link at 800 MHz.
- Typical temperature while testing: 76-81 C. Loading at stock clocks after a long run reached 93-94 C.
- On this driver, writing `0` to `pp_dpm_fclk` selects the fastest link speed, although the file lists it last.