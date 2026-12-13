# Copyright (c) 2026 LunaGrid contributors. MIT OR Apache-2.0.
# Build host only. End users do not run this script or need Rust.
param([string]$OutputDirectory = '')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
if (-not $OutputDirectory) { $OutputDirectory = Join-Path $root 'target\lunagrid-setup' }
$OutputDirectory = [IO.Path]::GetFullPath($OutputDirectory)
# The supplemental legal evidence applies to this exact dependency lock.
if ((Get-FileHash -LiteralPath (Join-Path $root 'Cargo.lock') -Algorithm SHA256).Hash -ne '4A1903468EF4FC4591F15BEADF7CAFDB2C3AA2966E01A6C9AEDBFDAE6FC75E55') { throw 'Cargo.lock changed: review dependency notices before releasing.' }
$icon = Join-Path $root 'assets\app-icon\LunaGrid.ico'
if ((Get-FileHash -LiteralPath $icon -Algorithm SHA256).Hash -ne 'B145F2A8C6A19361D9A967CE720FF2A093F662A4AA8CBF45DB572BC487C6FD74') { throw 'Original LunaGrid icon is missing or changed.' }
if ((Get-FileHash -LiteralPath (Join-Path $root 'assets\app-icon\LunaGrid.png') -Algorithm SHA256).Hash -ne '3CD6219DD179CFB2AEBB2E52CE255415F482C0D3944A9971E6967FA86FD20963') { throw 'Original LunaGrid window icon is missing or changed.' }
$target = 'x86_64-pc-windows-msvc'
$env:GRIDCRAFT_BUILD_CHANNEL = 'stable'
$env:GRIDCRAFT_REQUIRE_WINRES = '1'
$env:CARGO_TARGET_DIR = Join-Path $root 'target\lunagrid-build'
Remove-Item Env:GRIDCRAFT_VERSION,Env:CRAFT_FONTS_DIR,Env:CRAFT_FONTS_REQUIRED -ErrorAction SilentlyContinue
$nsis = Get-Command makensis.exe -ErrorAction SilentlyContinue
$compiler = if ($nsis) { $nsis.Source } else { Join-Path ${env:ProgramFiles(x86)} 'NSIS\makensis.exe' }
if (-not (Test-Path -LiteralPath $compiler -PathType Leaf)) { throw 'NSIS compiler is missing on the build host.' }
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
$payload = Join-Path $OutputDirectory 'payload'
# Do not reuse stale payload or binaries from failed builds.
if (Test-Path -LiteralPath $payload) { throw 'Payload already exists. Use a fresh output directory.' }
$installer = Join-Path $OutputDirectory 'LunaGrid-Setup.exe'
if (Test-Path -LiteralPath $installer) { throw 'Installer already exists. Use a fresh output directory.' }
Push-Location -LiteralPath $root
try {
    & cargo.exe build --locked --release -p gridcraft --target $target
    if ($LASTEXITCODE -ne 0) { throw 'Compilation failed; no installer created.' }
    $exe = Join-Path $env:CARGO_TARGET_DIR "$target\release\gridcraft.exe"
    if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) { throw 'Compiled executable missing.' }
    $legal = Join-Path $payload 'legal'
    New-Item -ItemType Directory -Force -Path $legal | Out-Null
    # Explicit staging only: never copy installed-app folders, user profiles or saved assistant state.
    Copy-Item -LiteralPath $exe -Destination (Join-Path $payload 'LunaGrid.exe')
    Copy-Item -LiteralPath $icon -Destination (Join-Path $payload 'LunaGrid.ico')
    foreach ($file in @('LICENSE-MIT','LICENSE-APACHE','NOTICE','NOTICE-LUNAGRID.txt','COPYRIGHT-LUNAGRID.txt','ATTRIBUTION.md','README.md','RELEASE-STATUS.md','DEPENDENCY-AUDIT.md','MODIFIED-FILES.md')) {
        Copy-Item -LiteralPath (Join-Path $root $file) -Destination $legal
    }
    Copy-Item -LiteralPath (Join-Path $root 'docs\brand\LICENSE-brand.txt') -Destination (Join-Path $legal 'UPSTREAM-BRAND-TERMS.txt')
    Copy-Item -LiteralPath (Join-Path $root 'docs\contributors.md') -Destination $legal
    Copy-Item -LiteralPath (Join-Path $root 'assets\app-icon\LICENSE.txt') -Destination (Join-Path $legal 'APP-ICON-LICENSE.txt')
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'INSTALLER-NOTICES.txt') -Destination $legal
    $nsisRoot = Split-Path -Parent $compiler
    $nsisLic = @(Get-ChildItem -LiteralPath $nsisRoot -File | Where-Object { $_.Name -match '^(COPYING|LICENSE|LICENCE)(\.|$)' })
    foreach ($f in $nsisLic) { Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $legal ('NSIS-' + $f.Name)) }
    & (Join-Path $PSScriptRoot 'Audit-Dependencies.ps1') -Target $target -OutputDirectory (Join-Path $legal 'dependency-license-review')
    # Keep the V3 verified supplemental notices in every later build with the same dependency lock.
    $supplement = Join-Path $root 'legal\v3-dependency-supplement'
    if (-not (Test-Path -LiteralPath $supplement -PathType Container)) { throw 'Required V3 dependency supplement is missing.' }
    Copy-Item -LiteralPath $supplement -Destination $legal -Recurse
    Copy-Item -LiteralPath (Join-Path $root 'V3-LEGAL-REVIEW.md') -Destination $legal
    # Defense in depth: the root of the payload is a strict allowlist. Reject known
    # credential/chat storage filenames and reparse points anywhere in staged content.
    $expectedRoot = @('LunaGrid.exe','LunaGrid.ico','legal')
    $actualRoot = @(Get-ChildItem -LiteralPath $payload -Force | ForEach-Object { $_.Name })
    if (@(Compare-Object -ReferenceObject $expectedRoot -DifferenceObject $actualRoot).Count -ne 0) { throw 'Unexpected installer payload contents.' }
    $unsafe = @(Get-ChildItem -LiteralPath $payload -Recurse -Force | Where-Object {
        ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
        $_.Name -match '(?i)(\.dpapi$|^(connection|chats)\.tmp$|^\.env($|\.)|^credentials\.json$|^secrets\.json$)'
    })
    if ($unsafe.Count -ne 0) { throw 'Potential private data or a reparse point was found in the installer payload. Nothing was packaged.' }
    Write-Host 'Staging check passed: application, original icon and legal files only. No known assistant-state files included.'
    # Generate an exact uninstall inventory, leaving unrelated files and user data alone.
    $uninstall = Join-Path $OutputDirectory 'uninstall-legal.nsh'
    $legalPrefix = $legal.TrimEnd('\') + '\'
    $lines = @(
        Get-ChildItem -LiteralPath $legal -Recurse -File | ForEach-Object {
            $rel = $_.FullName.Substring($legalPrefix.Length).Replace('$','$$')
            'Delete "$INSTDIR\legal\' + $rel + '"'
        }
        Get-ChildItem -LiteralPath $legal -Recurse -Directory | Sort-Object { $_.FullName.Length } -Descending | ForEach-Object {
            $rel = $_.FullName.Substring($legalPrefix.Length).Replace('$','$$')
            'RMDir "$INSTDIR\legal\' + $rel + '"'
        }
        'RMDir "$INSTDIR\legal"'
    )
    if ($PSVersionTable.PSVersion.Major -lt 6) {
        $lines | Set-Content -LiteralPath $uninstall -Encoding UTF8
    } else {
        $lines | Set-Content -LiteralPath $uninstall -Encoding utf8BOM
    }
    Push-Location -LiteralPath $PSScriptRoot
    try {
        & $compiler '/V3' "/DPAYLOAD=$payload" "/DOUTPUT=$installer" "/DUNINSTALL_LEGAL=$uninstall" 'LunaGrid-Setup.nsi'
        if ($LASTEXITCODE -ne 0) { throw 'NSIS failed; no verified installer.' }
    } finally { Pop-Location }
    if (-not (Test-Path -LiteralPath $installer -PathType Leaf)) { throw 'Installer output missing.' }
    (Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash + '  LunaGrid-Setup.exe' | Set-Content -LiteralPath (Join-Path $OutputDirectory 'SHA256SUMS.txt') -Encoding ascii
    Write-Host "Unsigned Windows release candidate installer created: $installer"
} finally { Pop-Location }
