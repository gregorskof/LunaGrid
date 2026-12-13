# LunaGrid contributors, 2026. MIT OR Apache-2.0.
# Conservative manifest inventory. Not a legal certification; inspect copied notices and bundled native code/assets.
param([string]$Target = 'x86_64-pc-windows-msvc', [Parameter(Mandatory=$true)][string]$OutputDirectory)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
Push-Location -LiteralPath $root
try {
    New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
    $raw = & cargo.exe metadata --locked --format-version 1 --filter-platform $Target
    if ($LASTEXITCODE -ne 0) { throw 'cargo metadata failed; no license certification is possible.' }
    $meta = ($raw -join "`n") | ConvertFrom-Json
    $rows = foreach ($p in $meta.packages) {
        $license = [string]$p.license
        $flag = 'REVIEW: missing declaration'
        if ($license) {
            $tokens = [regex]::Matches($license,'[A-Za-z0-9][A-Za-z0-9.+-]*') | ForEach-Object {$_.Value} | Where-Object {$_ -notin @('AND','OR','WITH')}
            $allowed = @('MIT','Apache-2.0','BSD-2-Clause','BSD-3-Clause','ISC','0BSD','Zlib','BSL-1.0','Unlicense','CC0-1.0','MIT-0','Apache-2.0-with-LLVM-exception','LLVM-exception')
            $other = @($tokens | Where-Object {$_ -notin $allowed})
            if ($other.Count -eq 0) {$flag = 'Recognized permissive expression; verify actual notices'} else {$flag = 'REVIEW: '+($other -join ', ')}
        }
        $dir = Split-Path -Parent $p.manifest_path
        $safe = ($p.name+'-'+$p.version+'-'+([BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes([string]$p.id)))).Replace('-','').Substring(0,12)) -replace '[^a-zA-Z0-9._-]','_'
        $noticeDir = Join-Path $OutputDirectory ('notices\'+$safe)
        $files = @(Get-ChildItem -LiteralPath $dir -File | Where-Object {$_.Name -match '^(LICENSE|LICENCE|COPYING|NOTICE|COPYRIGHT|UNLICENSE|AUTHORS)([._-]|$)'})
        if ($p.license_file) {
            $declared = Join-Path $dir $p.license_file
            if (Test-Path -LiteralPath $declared -PathType Leaf) { $files += Get-Item -LiteralPath $declared }
        }
        # Do not recursively copy the entire dependency source. Collect root and explicit license files.
        if ($files.Count -gt 0) {
            New-Item -ItemType Directory -Path $noticeDir -Force | Out-Null
            foreach($f in $files | Sort-Object FullName -Unique) { Copy-Item -LiteralPath $f.FullName -Destination $noticeDir -Force }
        }
        [pscustomobject]@{Name=$p.name;Version=$p.version;Source=$p.source;License=$license;LicenseFile=$p.license_file;NoticeFiles=($files.Name -join '; ');Status=$flag}
    }
    $rows | Sort-Object Name,Version | Export-Csv -Path (Join-Path $OutputDirectory 'dependency-licenses.csv') -NoTypeInformation -Encoding UTF8
    $rows | Where-Object {$_.Status -like 'REVIEW:*'} | Sort-Object Name,Version | Export-Csv -Path (Join-Path $OutputDirectory 'review-required.csv') -NoTypeInformation -Encoding UTF8
    @('Conservative Cargo workspace manifest inventory. Includes entries beyond the actual desktop runtime.','Review actual license texts, selected OR branches, vendored C/C++ and embedded assets, especially epaint_default_fonts and optional font inputs.','This is not a complete binary notice bundle or release approval. No secrets or workbook data are involved.') | Set-Content -Path (Join-Path $OutputDirectory 'README.txt') -Encoding UTF8
    Write-Host "License inventory written to $OutputDirectory; review required."
} finally { Pop-Location }
