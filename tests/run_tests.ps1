# Host tests: line finding and recognition of rendered fixtures.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$work = Join-Path $root 'work'
New-Item -ItemType Directory -Force $work | Out-Null
$daomai = if ($env:DAOMAI) { $env:DAOMAI } else { 'daomai' }  # needs 0.2.41 or later
Push-Location $root
try {
    foreach ($test in Get-ChildItem $PSScriptRoot -Filter 'test_*.tg') {
        $exe = Join-Path $work ($test.BaseName + $(if ($env:OS -eq 'Windows_NT') { '.exe' } else { '' }))
        & $daomai build $test.FullName -o $exe --path $root --release
        if ($LASTEXITCODE -ne 0) { exit 1 }
        & $exe
        if ($LASTEXITCODE -ne 0) { exit 1 }
    }
} finally { Pop-Location }
exit 0
