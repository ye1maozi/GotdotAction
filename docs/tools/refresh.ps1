param([string]$Godot='D:\godot\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe')
$ErrorActionPreference='Stop'
$root=(Resolve-Path "$PSScriptRoot\..\..").Path
$id='PixelDarkGod-Docs-'+[guid]::NewGuid().ToString('N')
$stage=Join-Path $env:TEMP $id
New-Item -ItemType Directory -Path $stage | Out-Null
if (!(Test-Path "$root\.godot\global_script_class_cache.cfg")) {
    & $Godot --headless --path $root --import
    if ($LASTEXITCODE) { throw "Import failed." }
}
try {
    foreach ($d in 'framework','game','assets','data','.godot') {
        New-Item -ItemType Junction -Path "$stage\$d" -Target "$root\$d" | Out-Null
    }
    Copy-Item "$root\icon.svg*","$PSScriptRoot\snapshot.gd","$PSScriptRoot\snapshot.tscn" -Destination $stage
    $cfg=(Get-Content -Raw -Encoding utf8 "$root\project.godot").Replace('GodotActionRPGKit-Campaign',$id)
    [IO.File]::WriteAllText("$stage\project.godot",$cfg,[Text.UTF8Encoding]::new($false))
    & $Godot --path $stage --headless --quit-after 30 res://snapshot.tscn 2>&1 | Tee-Object -FilePath "$stage\export.log"
    if ($LASTEXITCODE -or !(Test-Path "$stage\snapshot.json") -or (Select-String -Quiet -Path "$stage\export.log" -Pattern 'SCRIPT ERROR|^ERROR:')) { throw "See $stage\export.log" }
    Copy-Item "$stage\snapshot.json" "$PSScriptRoot\snapshot.json"
} finally {
    foreach ($d in 'framework','game','assets','data','.godot') {
        if (Test-Path -LiteralPath "$stage\$d") {
            $link=Get-Item -LiteralPath "$stage\$d" -Force
            if ($link.LinkType -eq 'Junction') { [IO.Directory]::Delete($link.FullName) }
        }
    }
}
python "$PSScriptRoot\build.py"
if ($LASTEXITCODE) { throw 'Build failed.' }
