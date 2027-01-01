@echo off
:: Move to the LFTP4WIN root directory
PUSHD "%~dp0.."
:: If this fails then exit
If %errorlevel% NEQ 0 goto:eof
setlocal
:: Set the path to a variable.
set "FIX_PERMS_PATH=%CD%"
:: Take ownership. At the root of a drive, only of the folders that are part of LFTP4WIN.
if "%FIX_PERMS_PATH:~3%"=="" (
    for %%F in (automation downloads help home keys system) do takeown /f "%FIX_PERMS_PATH%%%F" /r /skipsl
) else (
    takeown /f "%FIX_PERMS_PATH%" /r /skipsl
)
:: Reset permissions, with the function that each start of LFTP4WIN has for it. It does not go through links.
set "PSModulePath="
set "FIX_PERMS_SHELL=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%FIX_PERMS_SHELL%" set "FIX_PERMS_SHELL=%ProgramFiles%\PowerShell\7\pwsh.exe"
if not exist "%FIX_PERMS_SHELL%" set "FIX_PERMS_SHELL=%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh.exe"
echo Resetting the permissions, which takes some seconds
"%FIX_PERMS_SHELL%" -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command "$base = $env:FIX_PERMS_PATH; $text = [IO.File]::ReadAllText((Join-Path $base 'system\.core-cleanup')); . ([scriptblock]::Create([regex]::Match($text, '(?ms)^function Reset-Permission \{.*?^\}').Value)); $parts = if ($base.Length -gt 3) { $base } else { 'automation', 'downloads', 'help', 'home', 'keys', 'system' | ForEach-Object { $base + $_ } | Where-Object { [IO.Directory]::Exists($_) } }; $bad = @($parts | Where-Object { -not (Reset-Permission -Root $_ -Tmp (Join-Path $base 'system\tmp')) }); exit $bad.Count" && (
    echo The permissions were reset.
) || (
    echo Not every permission could be reset. Try again as administrator: right-click this file and choose "Run as administrator".
)
:: Press enter to exit the script
pause
