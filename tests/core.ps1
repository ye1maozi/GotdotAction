param([string]$Godot = 'D:\godot\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe')
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$stage = Join-Path $env:TEMP ('Kit-Core-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
# The test project deliberately has no game scripts, assets, class cache or autoloads.
Set-Content -LiteralPath "$stage\project.godot" -Value 'config_version=5' -Encoding ascii
Copy-Item -LiteralPath "$PSScriptRoot\core.gd" -Destination $stage
Copy-Item -LiteralPath "$project\framework" -Destination $stage -Recurse
$log = & $Godot --headless --path $stage --script res://core.gd 2>&1
$status = $LASTEXITCODE
$log | Write-Output
if ($status -ne 0 -or !($log -match 'CORE_PASS') -or ($log -match 'SCRIPT ERROR|^ERROR:')) {
    throw "Isolated framework tests failed in $stage"
}
