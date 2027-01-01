@echo off
setlocal
:: The path of this file, before the folder changes
set "FIX_PERMS_FILE=%~f0"
:: Move to the LFTP4WIN root directory
PUSHD "%~dp0.."
:: If this fails then exit
If %errorlevel% NEQ 0 goto:eof
:: Set the path to a variable.
set "FIX_PERMS_PATH=%CD%"
:: Take ownership and reset permissions, with the script at the end of this file
set "PSModulePath="
set "FIX_PERMS_SHELL=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%FIX_PERMS_SHELL%" set "FIX_PERMS_SHELL=%ProgramFiles%\PowerShell\7\pwsh.exe"
if not exist "%FIX_PERMS_SHELL%" set "FIX_PERMS_SHELL=%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh.exe"
"%FIX_PERMS_SHELL%" -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command "& ([scriptblock]::Create(([IO.File]::ReadAllText($env:FIX_PERMS_FILE) -split '# POWERSHELL PART\r?\n')[-1]))" && (
    echo The permissions were reset.
) || (
    echo Not every permission could be reset. Right-click this file and choose "Run as administrator" to try again.
)
:: From a network folder, PUSHD has made a drive letter
popd
:: Press enter to exit the script
pause
exit /b

# POWERSHELL PART
$ErrorActionPreference = 'Stop'
$base = $env:FIX_PERMS_PATH
# The function that each start of LFTP4WIN resets permissions with. It does not go through links.
$text = [IO.File]::ReadAllText((Join-Path $base 'system\.core-cleanup'))
. ([scriptblock]::Create([regex]::Match($text, '(?ms)^function Reset-Permission \{.*?^\}').Value))
$folders = $base
if ($base.Length -le 3) {
  # At the root of a drive, only the folders that are part of LFTP4WIN, and not one that is a link
  $folders = 'automation', 'downloads', 'help', 'home', 'keys', 'system' | ForEach-Object { Join-Path $base $_ } | Where-Object {
    [IO.Directory]::Exists($_) -and -not ([IO.File]::GetAttributes($_) -band [IO.FileAttributes]::ReparsePoint)
  }
}
$done = $true
foreach ($folder in $folders) {
  & "$env:SystemRoot\System32\takeown.exe" /f $folder /r /skipsl
  Write-Host "Resetting the permissions in $folder, which takes some seconds"
  if (-not (Reset-Permission -Root $folder -Tmp (Join-Path $base 'system\tmp'))) { $done = $false }
}
exit [int](-not $done)
