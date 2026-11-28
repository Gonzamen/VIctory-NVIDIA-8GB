# Starts the title with the settings this build was tuned with on an RTX 3070 8 GB (Ryzen 7 9700X, 32 GB RAM,
# Windows 11): Series S profile, DLSS upscaling, AMD FSR 3 frame generation (2x), and more of an 8 GB card for
# textures. Everything goes on to play-foxhound.ps1 (its options are described at its top).
#
#   .\scripts\play-8gb.ps1 -Exe 'D:\MyDump\game_scarlett_master.exe'
#
#   -SeriesX       the Series X profile at 2560x1440 with DLSS Quality (sharper, slower, more VRAM)
#   -Dlss <mode>   DLSS mode: quality (default), balanced, performance or dlaa. With -SeriesX, performance draws the
#                  scene at 1280x720 (as Series S does) with the Series X's own picture settings, upscaled to 1440p.
#                  (A 1080p display reported to the title, VICTORY_DISPLAY_MODE, is ignored by it: it still outputs
#                  4K, measured at 7 fps on the RTX 3070.)
#   -NoFrameGen    no frame generation
#   -PresetK       DLSS 4's transformer model: sharper, but on 8 GB it took enough of the card's memory that textures
#                  were refused about 4.5 times as often
#   -NoWaterLight  the water's tiled light left out: darker, bluer water, about 15 ms a frame less at sea
#   -Mfg <3-6>     betterVIctory's own optical-flow frame generation at that many frames shown per rendered one
#                  (measured by its author on an RTX 40 only)
#   -FactoryVram   the upstream VRAM reserves (3 GB kept for render targets, textures up to 80 % of the budget)
#   -Preload       every shader translated and the loading pipelines made before the game starts (after an update)
#   -NoPortConstants  the title's constants heap copied to the card's memory instead of read in place over PCIe
#                  (VICTORY_PORT_CONSTANTS=0)
#   -RtSkin        runs the title's skinning passes for the ray-tracing structures (CSComputeSkinning*), which are
#                  left out while the structure builder is off since nothing reads what they write
#   -WavePairs     the title's wave64 compute programs in the paired form (trustno1 PR #348, VICTORY_WAVE_PAIRS=1):
#                  each host thread runs two of the console's lanes. Translates the particle, triangle clip and
#                  underwater volumetric programs whose draws were dropped otherwise
#   -KeepRam <GB>  that many GB of the game's memory kept in RAM (VICTORY_KEEP_RAM_GB, trustno1 PR #568), so
#                  Windows does not trim it to the page file on a 32 GB PC
#   -TextureWaitsOnly  waits for memory to become resident only for textures, not plain buffers
#                  (VICTORY_WAIT_RESIDENT=textures, trustno1 PR #654)
#   -BestFit       textures placed in the smallest free range that fits (VICTORY_POOL_BEST_FIT=1, trustno1 PR #543),
#                  keeping larger free ranges for later textures on a full card
#   -NvidiaFloat   NVIDIA's own FMax and FMin for the console's float max, min and med3 (trustno1 PR #635). Off by
#                  default here (VICTORY_NVIDIA_FLOAT=0): with it, more vehicles and trees came out green on the RTX 3070
#   -NoMemoryStack the memory stack off (VICTORY_SLOT_EVICT, VICTORY_ALLOCATOR_TRIM, VICTORY_BUDGET_PACK = 0): on by
#                  default upstream since v2026.11.28.01, it gives unused texture slots back, takes old command
#                  allocators anew and packs small buffers together
#   -RayTracing    the title's own ray tracing (VICTORY_BVH_BUILDER=1, on by default in fxceless/victory-fork): light,
#                  shadows and reflections traced as on the console instead of estimated; much slower
#   -Lazy          what shaders write to memory the CPU never touches stays on the card instead of being copied
#                  back every frame (VICTORY_LAZY_LAND=1, VICTORY_LAZY_FETCH=1, trustno1 PRs #1038 and #1184)
#   -GpuTiming     a measuring run: the diagnostics build (cargo build --profile diag -p victory --features
#                  diagnostics) with every list timed on its own and the card's time logged by command. Much slower
#                  than a normal run; for finding where the card's time goes, not for playing
#   -Capture <dir> the diagnostics build with frame capture: F9 saves the next whole frame and every target it drew
#                  into <dir> (slower while saving; the pictures show the title, so keep them local)
param(
    [Parameter(Mandatory)][string]$Exe,
    [switch]$SeriesX,
    [ValidateSet('quality', 'balanced', 'performance', 'dlaa')][string]$Dlss,
    [switch]$NoFrameGen,
    [switch]$PresetK,
    [switch]$NoWaterLight,
    [ValidateRange(3, 6)][int]$Mfg,
    [switch]$FactoryVram,
    [switch]$Preload,
    [switch]$RtSkin,
    [switch]$NoPortConstants,
    [switch]$WavePairs,
    [ValidateRange(1, 28)][int]$KeepRam,
    [switch]$TextureWaitsOnly,
    [switch]$BestFit,
    [switch]$NvidiaFloat,
    [switch]$NoMemoryStack,
    [switch]$RayTracing,
    [switch]$Lazy,
    [switch]$GpuTiming,
    [string]$Capture
)

if (-not (Test-Path -LiteralPath $Exe -PathType Leaf)) {
    Write-Host "No such file: $Exe" -ForegroundColor Red
    exit 1
}

$more = @{
    # Textures picked up sooner after a scene change (upstream PR #168), and the screen-probe ray activation pass
    # that keeps paper decals from turning magenta (upstream PR #294).
    VICTORY_TEXTURE_CATCHUP   = '1'
    VICTORY_TEXTURE_STAGE_MS  = '64'
    VICTORY_EARLY_TEXTURES_MS = '32'
    VICTORY_ACTIVATE_RAYS     = '1'
}
if (-not $FactoryVram) {
    # Render targets take about 1.4 GB on Series S, not the fixed 3 GB kept for them, and FSR 3 frame generation needs
    # far less than the fifth of the budget held back for DLSS frame generation at 1440p on 12 GB. Measured on the
    # RTX 3070: texture refusals ~36,000 -> ~10,400 a minute, every FSR 3 frame still generated.
    $more.VICTORY_CARD_ROOM_FOR_TARGETS_MB = '1536'
    $more.VICTORY_TEXTURE_ROOM_PERCENT = '88'
}
if (-not $PresetK) { $more.VICTORY_DLSS_PRESET = 'default' }
if ($NoWaterLight) { $more.VICTORY_WATER_LIGHT = '0' }
if ($RtSkin) { $more.VICTORY_RT_SKIN = '1' }
if ($NoPortConstants) {
    # The title's constants heap as a copy in the card's memory instead of read in place from the PC's memory
    # (TaynanGT/Vice-Tay#115, RTX 3080 Ti: card time 55 -> 29 ms a frame, tree culling 4.5 -> 0.6 ms).
    $more.VICTORY_PORT_CONSTANTS = '0'
}

if ($WavePairs) { $more.VICTORY_WAVE_PAIRS = '1' }
if ($KeepRam) { $more.VICTORY_KEEP_RAM_GB = [string]$KeepRam }
if (-not $NvidiaFloat) { $more.VICTORY_NVIDIA_FLOAT = '0' }
if ($Lazy) {
    $more.VICTORY_LAZY_LAND = '1'
    $more.VICTORY_LAZY_FETCH = '1'
}
if ($RayTracing) { $more.VICTORY_BVH_BUILDER = '1' }
if ($NoMemoryStack) {
    $more.VICTORY_SLOT_EVICT = '0'
    $more.VICTORY_ALLOCATOR_TRIM = '0'
    $more.VICTORY_BUDGET_PACK = '0'
}
if ($BestFit) { $more.VICTORY_POOL_BEST_FIT = '1' }
if ($TextureWaitsOnly) { $more.VICTORY_WAIT_RESIDENT = 'textures' }

$launch = @{ Exe = $Exe; More = $more }
if (-not $SeriesX) { $launch.SeriesS = $true }
if ($Dlss) { $launch.Dlss = $Dlss }
if ($Mfg) {
    $launch.FrameGen = $true
    $launch.FrameGenX = $Mfg
} elseif (-not $NoFrameGen) {
    $launch.FrameGen = $true
}
if ($Preload) { $launch.Preload = $true }
if ($Capture) {
    New-Item -ItemType Directory -Force -Path $Capture | Out-Null
    $launch.Build = 'diag'
    $more.VICTORY_CAPTURE = $Capture
    $more.VICTORY_DUMP_TARGETS = '1'
}
if ($GpuTiming) {
    $launch.Build = 'diag'
    $more.VICTORY_GPU_TIMING = '1'
    $more.VICTORY_D3D12_DRED = '1'
}

& (Join-Path $PSScriptRoot 'play-foxhound.ps1') @launch
exit $LASTEXITCODE
