param(
    [string]$Godot = 'D:\godot\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe',
    [switch]$Render,
    [switch]$Maps,
    [switch]$MapView,
    [switch]$Crypt,
    [switch]$FrameTime,
    [switch]$Spatial,
    [switch]$Casts,
    [switch]$Scopes,
    [switch]$VerboseEngine,
    [switch]$Baseline
)
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$sourceName = 'GodotActionRPGKit-Campaign'
$folders = @('game','assets','data','.godot')
if ($Baseline) {
    $project = Join-Path (Split-Path -Parent $project) 'PixelDarkGod'
    $sourceName = 'PixelDarkGod-Desktop'
    if (-not (Test-Path "$project\.godot\global_script_class_cache.cfg")) { throw 'Import the reference project before comparing.' }
} else {
    $folders += 'framework'
}
if (-not (Test-Path "$project\.godot\global_script_class_cache.cfg")) {
    & $Godot --headless --path $project --import
    if ($LASTEXITCODE) { throw 'Import failed' }
}
$id = 'Kit-Campaign-Test-' + [guid]::NewGuid().ToString('N')
$stage = Join-Path $env:TEMP $id
New-Item -ItemType Directory -Path $stage | Out-Null
$config = (Get-Content -Raw -Encoding utf8 "$project\project.godot").Replace($sourceName,$id)
if (!$config.Contains("config/custom_user_dir_name=""$id""")) { throw 'Test profile isolation failed.' }
[IO.File]::WriteAllText("$stage\project.godot", $config, [Text.UTF8Encoding]::new($false))
$flags = @('--headless')
if ($Render) { $flags = @('--audio-driver','Dummy','--position','-4000,-4000','--resolution','1280x720') }
if ($VerboseEngine) { $flags += '--verbose' }
$pass = if ($Scopes) { 'SCOPE_PASS' } elseif ($Casts) { 'CAST_PASS' } elseif ($Spatial) { 'KIT_SPATIAL_PASS' } else { 'FLOW_PASS' }
$scene = if ($Scopes) { 'res://tests/scopes.tscn' } elseif ($Casts) { 'res://tests/casts.tscn' } elseif ($Spatial) { 'res://tests/performance/spatial.tscn' } elseif ($FrameTime) { 'res://tests/performance/frame_time.tscn' } else { 'res://tests/flow.tscn' }
$mode = if ($Crypt) { 'crypt' } elseif ($MapView) { 'map-view' } elseif ($Maps) { 'maps' } elseif ($Baseline) { 'baseline' } else { 'flow' }
Write-Output "Test output: $stage"
try {
    foreach ($d in $folders) {
        New-Item -ItemType Junction -Path "$stage\$d" -Target "$project\$d" | Out-Null
    }
    New-Item -ItemType Junction -Path "$stage\tests" -Target $PSScriptRoot | Out-Null
    Copy-Item "$project\icon.svg*" $stage
    & $Godot --path $stage @flags --disable-vsync --fixed-fps 60 --quit-after 9000 $scene -- $mode 2>&1 | Tee-Object -FilePath "$stage\run.log"
} finally {
    foreach ($d in $folders + 'tests') {
        if (!(Test-Path -LiteralPath "$stage\$d")) { continue }
        $link = Get-Item -Force -LiteralPath "$stage\$d"
        if ($link.LinkType -eq 'Junction') { [IO.Directory]::Delete($link.FullName) }
    }
}
if ($LASTEXITCODE -ne 0 -or !(Select-String -Quiet -Path "$stage\run.log" -Pattern $pass) -or (Select-String -Quiet -Path "$stage\run.log" -Pattern 'SCRIPT ERROR|^ERROR:')) {
    throw "Test failed. See $stage\run.log"
}
