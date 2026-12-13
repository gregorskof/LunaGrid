# LunaGrid contributors, 2026. MIT OR Apache-2.0.
# Local-only Windows source build. Never publishes, signs, or invokes the upstream installer.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
Set-Location -LiteralPath $root
Write-Host 'LunaGrid | Windows source preview' -ForegroundColor Cyan
Write-Host '1. English   2. Slovenščina'
$sl = (Read-Host 'Choose language / Izberi jezik') -eq '2'
function Say([string]$en, [string]$si) { if ($sl) { Write-Host $si -ForegroundColor Cyan } else { Write-Host $en -ForegroundColor Cyan } }
function Fail([string]$en,[string]$si) { if ($sl) { throw $si } else { throw $en } }
if (-not (Get-Command cargo.exe -ErrorAction SilentlyContinue)) { Fail 'Install Rust (MSVC) 1.95 or newer, then reopen this installer.' 'Namesti Rust (MSVC) 1.95 ali novejši in znova zaženi namestitev.' }
if (-not (Get-Command rustc.exe -ErrorAction SilentlyContinue)) { Fail 'Rust compiler not found.' 'Prevajalnik Rust ni bil najden.' }
if (-not (Test-Path (Join-Path $env:SystemRoot 'System32\curl.exe'))) { Say 'System curl is missing; the AI assistant will not be available.' 'Sistemski curl ni na voljo; pomočnik UI ne bo deloval.' }
$target = 'x86_64-pc-windows-msvc'
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { $target = 'aarch64-pc-windows-msvc' }
Say 'Builds from source using the pinned upstream dependencies. Internet access, Rust MSVC and Visual Studio C++ Build Tools with Windows SDK are required. No administrator access needed for the app install.' 'Gradnja iz izvorne kode s pripetimi odvisnostmi. Potrebni so internet, Rust MSVC in orodja Visual Studio C++ Build Tools z Windows SDK. Za namestitev programa ni potreben skrbnik.'
Say 'For private testing only. Do not redistribute the resulting binary until the dependency/asset notices and tests are reviewed.' 'Samo za zasebno testiranje. Binarne datoteke ne razširjaj pred pregledom odvisnosti, licenc in testov.'
if ((Read-Host 'Continue? [y/N] / Nadaljujem? [y/N]') -notmatch '^[yY]$') { exit 0 }
$env:GRIDCRAFT_BUILD_CHANNEL = 'stable'
$env:GRIDCRAFT_REQUIRE_WINRES = '1'
Remove-Item Env:GRIDCRAFT_VERSION -ErrorAction SilentlyContinue
Remove-Item Env:CRAFT_FONTS_DIR -ErrorAction SilentlyContinue
Remove-Item Env:CRAFT_FONTS_REQUIRED -ErrorAction SilentlyContinue
$env:CARGO_TARGET_DIR = Join-Path $root 'target\lunagrid-preview'
Say 'Compiling LunaGrid. The first build downloads and compiles dependencies.' 'Prevajanje LunaGrid. Prva gradnja prenese in prevede odvisnosti.'
& cargo.exe build --locked --release -p gridcraft --target $target
if ($LASTEXITCODE -ne 0) { Fail 'Cargo build failed. Do not install an old executable.' 'Gradnja Cargo ni uspela. Ne namesti stare izvršne datoteke.' }
$exe = Join-Path $env:CARGO_TARGET_DIR "$target\release\gridcraft.exe"
if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) { Fail 'Built executable not found.' 'Prevedena izvršna datoteka ni bila najdena.' }
Say 'Generating the dependency license inventory. Review all flagged licenses before publication.' 'Ustvarjanje seznama licenc odvisnosti. Pred objavo preglej vse označene licence.'
$report = Join-Path $root 'target\lunagrid-license-review'
& (Join-Path $PSScriptRoot 'Audit-Dependencies.ps1') -Target $target -OutputDirectory $report
$dest = Join-Path $env:LOCALAPPDATA 'Programs\Zovanion\LunaGrid'
New-Item -ItemType Directory -Path $dest -Force | Out-Null
Copy-Item -LiteralPath $exe -Destination (Join-Path $dest 'LunaGrid.exe') -Force
foreach ($file in @('LICENSE-MIT','LICENSE-APACHE','NOTICE','NOTICE-LUNAGRID.txt','COPYRIGHT-LUNAGRID.txt','ATTRIBUTION.md','README.md','RELEASE-STATUS.md','DEPENDENCY-AUDIT.md')) {
    Copy-Item -LiteralPath (Join-Path $root $file) -Destination $dest -Force
}
Copy-Item -LiteralPath (Join-Path $root 'docs\brand\LICENSE-brand.txt') -Destination (Join-Path $dest 'UPSTREAM-BRAND-TERMS.txt') -Force
Copy-Item -LiteralPath (Join-Path $root 'docs\contributors.md') -Destination $dest -Force
Copy-Item -LiteralPath (Join-Path $root 'assets\app-icon\LICENSE.txt') -Destination (Join-Path $dest 'APP-ICON-LICENSE.txt') -Force
$licDest = Join-Path $dest 'dependency-license-review'
New-Item -ItemType Directory -Path $licDest -Force | Out-Null
Copy-Item -Path (Join-Path $report '*') -Destination $licDest -Recurse -Force
$wsh = New-Object -ComObject WScript.Shell
$menu = [Environment]::GetFolderPath('Programs')
$shortcut = $wsh.CreateShortcut((Join-Path $menu 'LunaGrid.lnk'))
$shortcut.TargetPath = Join-Path $dest 'LunaGrid.exe'
$shortcut.WorkingDirectory = $dest
$shortcut.IconLocation = "$($shortcut.TargetPath),0"
$shortcut.Description = 'LunaGrid - open-source spreadsheet'
$shortcut.Save()
if ((Read-Host 'Desktop shortcut? [y/N] / Bližnjica na namizju? [y/N]') -match '^[yY]$') {
    $desktop = [Environment]::GetFolderPath('DesktopDirectory')
    $link = $wsh.CreateShortcut((Join-Path $desktop 'LunaGrid.lnk'))
    $link.TargetPath = $shortcut.TargetPath; $link.WorkingDirectory = $dest; $link.IconLocation = $shortcut.IconLocation; $link.Save()
}
Say "Installed for your account: $dest" "Nameščeno za tvoj račun: $dest"
Say 'In View > Interface language, choose Slovenščina. Click AI Assistant in the title bar.' 'V meniju Pogled > Jezik vmesnika izberi Slovenščina. Klikni Pomočnik UI v naslovni vrstici.'
if ((Read-Host 'Launch now? [y/N] / Zaženem zdaj? [y/N]') -match '^[yY]$') { Start-Process -FilePath $shortcut.TargetPath -WorkingDirectory $dest }
