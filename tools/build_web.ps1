[CmdletBinding()]
param(
    [string]$Godot = $env:GODOT,
    [string]$OutputDirectory = 'exports/web'
)

$ErrorActionPreference = 'Stop'
if (-not $Godot) { $Godot = 'godot' }
$godotExe = (Get-Command -Name $Godot -CommandType Application -ErrorAction Stop).Source
$project = Split-Path -Parent $PSScriptRoot
if (-not [IO.Path]::IsPathRooted($OutputDirectory)) {
    $OutputDirectory = Join-Path $project $OutputDirectory
}
$output = [IO.Path]::GetFullPath($OutputDirectory)
if (Test-Path -LiteralPath $output) {
    if (-not (Test-Path -LiteralPath $output -PathType Container) -or (Get-ChildItem -LiteralPath $output -Force | Select-Object -First 1)) {
        throw "The Web export needs an empty output directory: $output"
    }
}

$runtime = @('project.godot', 'export_presets.cfg', 'icon.svg', 'icon.svg.import', 'assets', 'data', 'framework', 'game')
$revision = git -C $project rev-parse --verify HEAD
if ($LASTEXITCODE -ne 0) { throw 'Commit the project before building the Web release.' }
$files = git -C $project -c core.quotePath=false ls-tree -r --name-only $revision -- @runtime
if ($LASTEXITCODE -ne 0) { throw 'Cannot list the committed runtime files.' }
$privateFile = '(^|/)(\.env($|\.)|\.godot/|\.git/|assets_original_backup/|export_credentials\.cfg$|profile\.json$|char_\d+\.json($|\.)|id_(rsa|ed25519)($|\.))|\.(pem|key|p12|pfx|jks|keystore)$'
if ($files | Where-Object { $_ -match $privateFile } | Select-Object -First 1) {
    throw 'A credential, backup, or local save file was found in the committed runtime files.'
}

$tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd([IO.Path]::DirectorySeparatorChar)
$stage = Join-Path $tempRoot ('GotdotAction-Web-' + [guid]::NewGuid().ToString('N'))
$stageProject = Join-Path $stage 'project'
$site = Join-Path $stage 'site'
$archive = Join-Path $stage 'project.tar'
$log = Join-Path $stage 'godot.log'
[IO.Directory]::CreateDirectory($stageProject) | Out-Null
[IO.Directory]::CreateDirectory($site) | Out-Null

try {
    git -C $project archive --format=tar "--output=$archive" $revision -- @runtime
    if ($LASTEXITCODE -ne 0) { throw 'Cannot archive the committed project.' }
    tar -xf $archive -C $stageProject
    if ($LASTEXITCODE -ne 0) { throw 'Cannot unpack the project for export.' }

    & $godotExe --headless --path $stageProject --import *> $log
    if ($LASTEXITCODE -ne 0 -or (Select-String -Path $log -Pattern '^ERROR:|^SCRIPT ERROR:' -Quiet)) {
        Get-Content -LiteralPath $log -Tail 35
        throw 'Godot could not import the committed project.'
    }

    & $godotExe --headless --path $stageProject --export-release Web (Join-Path $site 'index.html') *> $log
    if ($LASTEXITCODE -ne 0 -or (Select-String -Path $log -Pattern '^ERROR:|^SCRIPT ERROR:' -Quiet)) {
        Get-Content -LiteralPath $log -Tail 35
        throw 'Web export failed. Check that the matching Godot Web export templates are installed.'
    }

    foreach ($name in @('index.html', 'index.js', 'index.wasm', 'index.pck')) {
        if (-not (Test-Path -LiteralPath (Join-Path $site $name) -PathType Leaf)) {
            throw "Godot did not produce $name."
        }
    }
    [IO.File]::WriteAllText((Join-Path $site '.nojekyll'), '')
    [IO.Directory]::CreateDirectory($output) | Out-Null
    [IO.File]::WriteAllText((Join-Path $output '.gdignore'), '')
    foreach ($file in Get-ChildItem -LiteralPath $site -File -Force) {
        Copy-Item -LiteralPath $file.FullName -Destination (Join-Path $output $file.Name)
    }
    Write-Output "Web export from $revision"
    Write-Output (Join-Path $output 'index.html')
} finally {
    $resolvedStage = (Resolve-Path -LiteralPath $stage).ProviderPath
    if ([IO.Path]::GetDirectoryName($resolvedStage) -eq $tempRoot -and (Split-Path -Leaf $resolvedStage) -like 'GotdotAction-Web-*') {
        Remove-Item -LiteralPath $resolvedStage -Recurse -Force
    }
}
