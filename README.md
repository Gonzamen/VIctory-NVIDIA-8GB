# VIctory-NVIDIA 8 GB mix

A build of the VIctory compatibility layer, which runs your own Xbox Series X|S dump of the title natively on
Windows, tuned for **8 GB NVIDIA cards**. It is [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA)
with community changes merged on top and settings measured on an **RTX 3070 8 GB**.

> **This repository contains no game files, code or assets, and no NVIDIA or AMD binaries.** You need your own
> legally obtained dump of the title's Xbox Series build **v1.0.2.1**. It is not affiliated with or endorsed by the
> title's developer or publisher, nor by NVIDIA or AMD. See [docs/asset-policy.md](docs/asset-policy.md).

## What is in it

| Part | Source | What it gives |
|---|---|---|
| Base | [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) `64d4931` (itself on [readmet3xt-lab/foxhound](https://github.com/readmet3xt-lab/foxhound)) | DLSS upscaling, AMD FSR 3 frame generation on RTX 20/30, F1 settings menu, F3 stats panel, water without dark blocks, native DualShock 4 / DualSense support |
| Lit interiors, Reflex, 8 GB tuning | [mazenelnahal11/betterVIctory-Nvidia](https://github.com/mazenelnahal11/betterVIctory-Nvidia) `a6b73686`, merged by hand onto the newer base | A minimum ambient light so unlit rooms are no longer pitch black (`VICTORY_AMBIENT_FLOOR`, tunable in F1), NVIDIA Reflex, the constants heap read in place (`VICTORY_PORT_CONSTANTS=1`), optional 3x-6x optical-flow frame generation, GTA PC mouse and keyboard controls |
| Clean reflections | [trustno1-coder/VIctory-NVIDIA PR #428](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/428) by PsyloZ | No white grain on glossy floors and counters indoors; glass and eyes no longer glow white or violet; water keeps its reflection |
| 8 GB settings | this repository, `scripts/play-8gb.ps1` | More of the card's memory for textures, DLSS's default model, faster texture catch-up and the magenta-decal fix from the community (see below) |

Every author's commits are kept in the history. The full upstream README, with how everything underneath works,
is in [docs/README-trustno1.md](docs/README-trustno1.md).

## Measured on an RTX 3070 8 GB

Ryzen 7 9700X, 32 GB RAM, Windows 11, NVIDIA driver 610.88. Series S profile with DLSS and FSR 3 frame generation
(2x), in the first house and its surroundings, warm caches, one PC.

| | |
|---|---|
| Frames rendered | about 15-17 a second (median), up to 28 |
| Frames shown with FSR 3 frame generation | about twice that, 30-34 |
| Crashes or device losses | none in sessions of up to 25 minutes |

What the 8 GB settings changed, each measured on the same card:

| Setting | Before | After |
|---|---|---|
| Render-target reserve 1.5 GB (not a fixed 3 GB) and textures up to 88 % of the budget (not 80 %) | ~36,000 texture refusals a minute | ~10,400 a minute, every FSR 3 frame still generated |
| DLSS default model instead of preset K (transformer) | ~47,500 texture refusals a minute | ~10,250 a minute |

`VICTORY_CARD_BUFFERS_MIN_KB=64`, which moves small title buffers into the card's memory, is already part of the
base's settings; in an earlier build on this card it measured about 38 % more frames than without it.

## Quick start

You need Windows 10 or 11, 32 GB of RAM (16 GB works with more stutter), an SSD, and an NVIDIA GeForce RTX card
with a recent driver.

1. Install [Rust](https://rustup.rs) and the
   [Visual Studio Build Tools](https://visualstudio.microsoft.com/visual-cpp-build-tools/) with
   "Desktop development with C++".
2. Clone and build:

   ```powershell
   git clone https://github.com/Gonzamen/VIctory-NVIDIA-8GB
   cd VIctory-NVIDIA-8GB
   cargo build --release --locked -p victory
   ```

3. Fetch the vendor files once. They come from NVIDIA's and AMD's own GitHub releases and are checked before use:
   - `Get-NVIDIA-DLSS.cmd`: DLSS and Streamline, about 70 MB
   - `Get-AMD-FSR.cmd`: FSR 3 frame generation, about 30 MB
4. Run **`PLAY-8GB.cmd`**. The first time it asks for the full path of your `game_scarlett_master.exe` and remembers
   it in `game-path.txt`.

The first start of a new build restarts itself once and stutters while shaders and pipelines are made. It gets
smoother from the second start on.

**Controller:** a DualShock 4 or DualSense is read natively over USB or Bluetooth, and rumbles. Close DS4Windows or
any similar tool first, or every button may arrive twice. Xbox pads work as they are.

**In game:** **F1** opens the settings menu and **F3** shows frame rate, frame generation, VRAM and RAM. With the
GTA PC controls, **F8** releases the mouse.

## Options

Add them after `PLAY-8GB.cmd`, or pass them to `scripts\play-8gb.ps1 -Exe <path>`:

| Option | What it does |
|---|---|
| `-SeriesX` | Series X profile at 2560x1440 with DLSS Quality: sharper, slower, more VRAM (better on 12 GB cards) |
| `-NoFrameGen` | No frame generation |
| `-NoWaterLight` | Leaves out the water's tiled light: darker, bluer water, about 15 ms a frame less at sea |
| `-PresetK` | DLSS 4 transformer model: sharper, but more textures go missing on 8 GB |
| `-Mfg 3` (up to 6) | betterVIctory's own optical-flow frame generation; its author measured it on an RTX 40 only |
| `-FactoryVram` | The base's own VRAM reserves |
| `-Preload` | Translates every shader and makes the loading pipelines before starting, after an update |

## Known problems

- **No real ray tracing on NVIDIA yet.** Light that bounces indoors and reflections are estimated, so some rooms
  are flatter or darker than on the console.
- On 8 GB, some textures still arrive late or stay soft in busy places.
- New areas stutter the first time while their pipelines are made.

## Credits and license

Built on the work of many people: [Marvisak/VIctory](https://github.com/Marvisak/VIctory) and its forks,
[readmet3xt-lab/foxhound](https://github.com/readmet3xt-lab/foxhound),
[trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) and its contributors,
[mazenelnahal11/betterVIctory-Nvidia](https://github.com/mazenelnahal11/betterVIctory-Nvidia), and PsyloZ (PR #428).
The full list is in [docs/README-trustno1.md](docs/README-trustno1.md#credits).

GPL-3.0-or-later, as upstream: [LICENSE](LICENSE).
