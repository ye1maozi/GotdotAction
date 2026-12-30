param(
    [string]$Godot = 'D:\godot\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe',
    [switch]$Render,
    [switch]$Maps,
    [switch]$All,
    [switch]$Baseline
)
$ErrorActionPreference = 'Stop'
if (!$Baseline) {
    & python "$PSScriptRoot/audit.py"
    if ($LASTEXITCODE) { throw 'Dependency audit failed' }
    & "$PSScriptRoot/core.ps1" -Godot $Godot
}
if (!$Maps -or $All) {
    & "$PSScriptRoot/campaign.ps1" -Godot $Godot -Render:$Render -Baseline:$Baseline
}
if ($Maps -or $All) {
    & "$PSScriptRoot/campaign.ps1" -Godot $Godot -Maps -Render:$Render -Baseline:$Baseline
}
if ($All -and !$Baseline) {
    & "$PSScriptRoot/campaign.ps1" -Godot $Godot -Scopes
    & "$PSScriptRoot/campaign.ps1" -Godot $Godot -Spatial
    & "$PSScriptRoot/campaign.ps1" -Godot $Godot -Casts
}
