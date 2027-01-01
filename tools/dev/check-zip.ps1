#Requires -Version 7
# Fails when the zip that GitHub serves holds a file that .gitattributes marks
# export-ignore, or lacks a file that every install needs. Runs on GitHub.
param([Parameter(Mandatory)][string]$Url)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../..").Path

$ignored = @(Get-Content -LiteralPath "$root/.gitattributes" | Where-Object { $_ -match '^/(\S+)\s+export-ignore$' } | ForEach-Object { $Matches[1] })
if (-not $ignored) { throw 'No export-ignore line was found in .gitattributes.' }

$file = [IO.Path]::GetTempFileName()
try {
    Invoke-WebRequest -Uri $Url -OutFile $file -MaximumRetryCount 3 -RetryIntervalSec 10
    $zip = [IO.Compression.ZipFile]::OpenRead($file)
    # Without the one folder that everything in the zip is in.
    try { $names = @($zip.Entries.FullName | ForEach-Object { ($_ -split '/', 2)[1].TrimEnd('/') } | Where-Object { $_ }) }
    finally { $zip.Dispose() }
}
finally { Remove-Item -LiteralPath $file }

$problems = @()
foreach ($path in $ignored) {
    $found = @($names | Where-Object { $_ -ceq $path -or $_.StartsWith("$path/", 'Ordinal') })
    if ($found) { $problems += "$path is in the zip: $($found.Count) entries" }
    # A line for something that is not there protects nothing.
    if (-not (Test-Path -LiteralPath "$root/$path")) { $problems += "$path is not in the repository" }
}
# A name that starts with a dot is for developers. .gitattributes itself is not unpacked, or deleted after it.
$hidden = @($names | Where-Object { $_ -match '^\.[^/]+$' -and $_ -cne '.gitattributes' })
if ($hidden) { $problems += "no export-ignore line for: $($hidden -join ', ')" }
foreach ($path in 'Double Click Me - WinSCP Startup.cmd', 'system/.core-cleanup', 'system/etc/bash.bashrc') {
    if ($path -cnotin $names) { $problems += "$path is not in the zip" }
}
if ($problems) { $problems | ForEach-Object { Write-Host "[FAIL] $_" }; exit 1 }
Write-Host "[PASS] $($names.Count) entries, and nothing of: $($ignored -join ', ')"
