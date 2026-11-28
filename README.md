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
| Base | [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) up to `9ce3cf9` (v2026.11.28.03, itself on [readmet3xt-lab/foxhound](https://github.com/readmet3xt-lab/foxhound)) | DLSS upscaling, AMD FSR 3 frame generation on RTX 20/30, F1 settings menu, F3 stats panel, water without dark blocks, native DualShock 4 / DualSense support, mouse and keyboard (F1), the memory stack (unused texture slots given back, small buffers packed) on by default |
| Lit interiors, Reflex, 8 GB tuning | [mazenelnahal11/betterVIctory-Nvidia](https://github.com/mazenelnahal11/betterVIctory-Nvidia) `a6b73686`, merged by hand onto the newer base | A minimum ambient light so unlit rooms are no longer pitch black (`VICTORY_AMBIENT_FLOOR`, tunable in F1), NVIDIA Reflex, the constants heap read in place (`VICTORY_PORT_CONSTANTS=1`), optional 3x-6x optical-flow frame generation, GTA PC mouse and keyboard controls |
| Clean reflections | [trustno1-coder/VIctory-NVIDIA PR #428](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/428) by PsyloZ | No white grain on glossy floors and counters indoors; glass and eyes no longer glow white or violet; water keeps its reflection |
| 1440p HUD scale | [trustno1 PR #541](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/541) by Remorc-e | Series X's 1440p output no longer draws the HUD and menus 1.5x too large |
| Paired wave64 shaders | [trustno1 PR #348](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/348), merged by hand | With `-WavePairs`, the title's wave64 compute programs that did not translate before (particles on models, triangle clip, underwater volumetrics) do, and their draws are no longer dropped |
| CPU and VRAM performance | trustno1 PRs [#635](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/635), [#641](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/641), [#516](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/516), [#614](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/614), [#537](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/537) (without `panic = "abort"`), [#542](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/542), and the opt-in [#543](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/543), [#568](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/568), [#654](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/654) | NVIDIA's own float min/max in shaders, title copies from half a MiB searched on the card, fewer lock waits on the CPU, an AVX2/ThinLTO build |
| Picture fixes | trustno1 PRs [#534](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/534), [#656](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/656), [#686](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/686) | No black specks or black sun glints from NaNs, heap samplers keep the console's point mips when anisotropic, the ocean's height map is read back again after its memory is reused |
| Fewer black objects on 8 GB | [trustno1 PR #669](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/669) by Mit1123 | Textures never seen before are admitted just over the room line by their real size instead of a flat 64 MiB reserve, so faces and objects stop drawing black on a full card (about 8,750 admitted in a 6-minute Series X run, same frame rate); Bink movie and FSR 3 handling in cutscenes |
| 8 GB fixes and less copying | trustno1 PRs [#1179](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1179), [#1337](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1337), [#1197](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1197), [#1273](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1273), [#1298](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1298) (in place of #614), [#1038](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1038) and [#1184](https://github.com/trustno1-coder/VIctory-NVIDIA/pull/1184) | Textures not yet on the card sample neutral grey, not zero (fewer green surfaces); the pool fills its fullest blocks first; vehicle vertex blocks read past their window; NVIDIA runs the wide tile lists; large GPU-written buffers are write-watched, and with `-Lazy` what the CPU never reads stays on the card. Series S over 15 minutes: 17.6 -> 19.9 fps, 3 ms less CPU a frame |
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

Series X with DLSS Performance (`-SeriesX -Dlss performance -NoPortConstants -WavePairs -KeepRam 14 -TextureWaitsOnly -BestFit`),
same place: about 12.6 frames rendered a second before the CPU and VRAM changes, 12.5-14.2 after, with the slowest tenth of
frames up from about 3 to 11. Series S with the same options and -NvidiaFloat off: about 19 a second over 8.6 minutes, 20 with -BestFit.

Some vehicles and trees still come out bright green now and then: a known upstream problem with no fix yet
([trustno1 #218](https://github.com/trustno1-coder/VIctory-NVIDIA/issues/218)).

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
| `-Dlss <mode>` | `quality` (default), `balanced`, `performance` or `dlaa`. With `-SeriesX`, `performance` draws the scene at 1280x720 with the Series X's picture settings, upscaled to 1440p |
| `-NoPortConstants` | The title's constants heap copied to the card instead of read over PCIe: faster when the card is the limit (Series X) |
| `-WavePairs` | The paired wave64 shader form: every compute program translates |
| `-KeepRam <GB>` | Keeps that many GB of the game in RAM so Windows does not page it out (14 on a 32 GB PC) |
| `-TextureWaitsOnly` | Waits for memory to become resident only for textures, not plain buffers |
| `-Lazy` | What shaders write to memory the CPU never touches stays on the card instead of being copied back every frame (on by default in `jugar.ps1`) |
| `-BestFit` | Places textures in the smallest free range that fits, to keep the card's memory less fragmented |
| `-RtSkin` | Runs the ray-tracing skinning passes, left out while nothing reads them |
| `-GpuTiming` / `-Capture <dir>` | Measuring runs with the diagnostics build: the card's time by command, or F9 frame captures |
| `-NoFrameGen` | No frame generation |
| `-NoWaterLight` | Leaves out the water's tiled light: darker, bluer water, about 15 ms a frame less at sea |
| `-PresetK` | DLSS 4 transformer model: sharper, but more textures go missing on 8 GB |
| `-Mfg 3` (up to 6) | betterVIctory's own optical-flow frame generation; its author measured it on an RTX 40 only |
| `-FactoryVram` | The base's own VRAM reserves |
| `-Preload` | Translates every shader and makes the loading pipelines before starting, after an update |

## Known problems

- **No real ray tracing on NVIDIA yet.** Light that bounces indoors and reflections are estimated, so some rooms
  are flatter or darker than on the console.
- On 8 GB, some textures still arrive late or stay soft in busy places, more so with `-SeriesX`.
- New areas stutter the first time while their pipelines are made.

## Credits and license

Built on the work of many people: [Marvisak/VIctory](https://github.com/Marvisak/VIctory) and its forks,
[readmet3xt-lab/foxhound](https://github.com/readmet3xt-lab/foxhound),
[trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) and its contributors,
[mazenelnahal11/betterVIctory-Nvidia](https://github.com/mazenelnahal11/betterVIctory-Nvidia), PsyloZ (PR #428), Remorc-e (PR #541) and the authors of the trustno1 PRs listed above.
The full list is in [docs/README-trustno1.md](docs/README-trustno1.md#credits).

GPL-3.0-or-later, as upstream: [LICENSE](LICENSE).
