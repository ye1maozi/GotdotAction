param(
    [string]$Godot = 'D:\godot\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe',
    [switch]$Compare,
    [switch]$Render
)

$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/campaign.ps1" -Godot $Godot -Spatial

if ($Compare) {
    foreach ($baseline in @($true,$false)) {
        if ($baseline) { Write-Output 'PixelDarkGod' } else { Write-Output 'GodotActionRPGKit' }
        & "$PSScriptRoot/campaign.ps1" -Godot $Godot -FrameTime -Baseline:$baseline -Render:$Render
    }
}
