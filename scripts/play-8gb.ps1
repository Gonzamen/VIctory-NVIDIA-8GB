# Starts the title with the settings this build was tuned with on an RTX 3070 8 GB (Ryzen 7 9700X, 32 GB RAM,
# Windows 11): Series S profile, DLSS upscaling, AMD FSR 3 frame generation (2x), and more of an 8 GB card for
# textures. Everything goes on to play-foxhound.ps1 (its options are described at its top).
#
#   .\scripts\play-8gb.ps1 -Exe 'D:\MyDump\game_scarlett_master.exe'
#
#   -SeriesX       the Series X profile at 2560x1440 with DLSS Quality (sharper, slower, more VRAM)
#   -NoFrameGen    no frame generation
#   -PresetK       DLSS 4's transformer model: sharper, but on 8 GB it took enough of the card's memory that textures
#                  were refused about 4.5 times as often
#   -NoWaterLight  the water's tiled light left out: darker, bluer water, about 15 ms a frame less at sea
#   -Mfg <3-6>     betterVIctory's own optical-flow frame generation at that many frames shown per rendered one
#                  (measured by its author on an RTX 40 only)
#   -FactoryVram   the upstream VRAM reserves (3 GB kept for render targets, textures up to 80 % of the budget)
#   -Preload       every shader translated and the loading pipelines made before the game starts (after an update)
#   -RtSkin        runs the title's skinning passes for the ray-tracing structures (CSComputeSkinning*), which are
#                  left out while the structure builder is off since nothing reads what they write
param(
    [Parameter(Mandatory)][string]$Exe,
    [switch]$SeriesX,
    [switch]$NoFrameGen,
    [switch]$PresetK,
    [switch]$NoWaterLight,
    [ValidateRange(3, 6)][int]$Mfg,
    [switch]$FactoryVram,
    [switch]$Preload,
    [switch]$RtSkin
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

$launch = @{ Exe = $Exe; More = $more }
if (-not $SeriesX) { $launch.SeriesS = $true }
if ($Mfg) {
    $launch.FrameGen = $true
    $launch.FrameGenX = $Mfg
} elseif (-not $NoFrameGen) {
    $launch.FrameGen = $true
}
if ($Preload) { $launch.Preload = $true }

& (Join-Path $PSScriptRoot 'play-foxhound.ps1') @launch
exit $LASTEXITCODE
