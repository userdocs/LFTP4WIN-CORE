@echo off
setlocal
:: Closes the programs that run from this LFTP4WIN folder, and no others, and removes what the folder leaves in the registry.
:: "remove from this pc.cmd" starts this file with the word task. Then the scheduled task of lftpsync goes as well.
set "LFTP4WIN_HELPER=%~f0"
set "LFTP4WIN_TASK="
if /i "%~1"=="task" set "LFTP4WIN_TASK=yes"
:: A window that stands in this folder would hold the drive
cd /d "%SystemRoot%"
set "PSModulePath="
set "LFTP4WIN_SHELL=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%LFTP4WIN_SHELL%" set "LFTP4WIN_SHELL=%ProgramFiles%\PowerShell\7\pwsh.exe"
if not exist "%LFTP4WIN_SHELL%" set "LFTP4WIN_SHELL=%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh.exe"
"%LFTP4WIN_SHELL%" -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command "& ([scriptblock]::Create(([IO.File]::ReadAllText($env:LFTP4WIN_HELPER) -split '# POWERSHELL PART\r?\n')[-1]))"
set "LFTP4WIN_EXIT=%errorlevel%"
:: In one line, because the drive may be gone when a key is pressed
pause & exit /b %LFTP4WIN_EXIT%

# POWERSHELL PART
$ErrorActionPreference = 'Stop'
$base = [IO.Path]::GetDirectoryName([IO.Path]::GetDirectoryName($env:LFTP4WIN_HELPER))
$system = [IO.Path]::Combine($base, 'system')
# An empty file, with a name that is nowhere else. What lies below the folder that has it is of this install, however
# Windows writes the path: through a link, with another drive letter, or beside a folder with nearly the same name.
$marker = "lftp4win-$([Guid]::NewGuid().ToString('N')).tmp"
$editors = 'notepad++', 'Code', 'VSCodium'
$script:left = $false

function Test-System {
  param([string]$Path)
  try { $Path -and [IO.File]::Exists([IO.Path]::Combine($Path, $marker)) } catch { $false }
}

function Test-Own {
  param([string]$Path)
  try {
    while ($Path) {
      $Path = [IO.Path]::GetDirectoryName($Path)
      if (Test-System $Path) { return $true }
    }
  } catch { }
  $false
}

function Write-Left {
  param([string]$Text)
  Write-Host $Text
  $script:left = $true
}

function Get-OwnProcess {
  foreach ($one in Get-CimInstance Win32_Process -Property ProcessId, ExecutablePath) {
    if (Test-Own $one.ExecutablePath) { Get-Process -Id $one.ProcessId -ErrorAction SilentlyContinue }
  }
}

# An editor with a window may hold work that is not saved, so it is never forced to close.
function Get-Closable {
  $own = @(Get-OwnProcess)
  $open = @($own | Where-Object { $_.Name -in $editors -and $_.MainWindowHandle -ne 0 } | ForEach-Object { $_.Name })
  $own | Where-Object { $_.Name -notin $open }
}

function Close-Program {
  $own = @(Get-OwnProcess)
  if (-not $own) { return }
  Write-Host "Closing: $(($own.Name | Sort-Object -Unique) -join ', ')"
  # First the way a click on the cross does it
  $windows = @($own | Where-Object { $_.MainWindowHandle -ne 0 })
  foreach ($process in $windows) { try { $null = $process.CloseMainWindow() } catch { } }
  for ($i = 0; $i -lt 40 -and ($windows | Where-Object { -not $_.HasExited }); $i++) { Start-Sleep -Milliseconds 250 }
  # More than once, because one that is still running can start another
  for ($i = 0; $i -lt 10; $i++) {
    $own = @(Get-Closable)
    if (-not $own) { break }
    foreach ($process in $own) { try { $process.Kill() } catch { } }
    Start-Sleep -Milliseconds 300
  }
}

function Remove-RegistryValue {
  foreach ($hive in 'CurrentUser', 'LocalMachine') {
    $root = [Microsoft.Win32.RegistryKey]::OpenBaseKey($hive, 'Registry64')
    # Cygwin writes the first at every start, and its setup wrote the others in installs from before
    foreach ($name in 'Installations', 'setup', 'setup\x86_64') {
      $key = $root.OpenSubKey("Software\Cygwin\$name")
      if (-not $key) { continue }
      foreach ($value in $key.GetValueNames()) {
        if (-not (Test-System ("$($key.GetValue($value))" -replace '^\\\?\?\\'))) { continue }
        try {
          $root.OpenSubKey("Software\Cygwin\$name", $true).DeleteValue($value)
          Write-Host "Removed from the registry: $($key.Name)\$value"
        } catch {
          Write-Left "Still in the registry: $($key.Name)\$value. Right-click this file and choose `"Run as administrator`" to remove it."
        }
      }
    }
  }
}

function Remove-SyncTask {
  try {
    $service = New-Object -ComObject Schedule.Service
    $service.Connect()
    $folder = $service.GetFolder('\')
    $task = $folder.GetTasks(1) | Where-Object { $_.Name -eq 'lftpsync' }
    if (-not $task) { return }
    $path = @($task.Definition.Actions | ForEach-Object { "$($_.Path)".Trim('"') }) -join ', '
    if ($path -like '*\scripts\lftpsync.cmd' -and (Test-System ($path -replace '\\scripts\\lftpsync\.cmd$'))) {
      $folder.DeleteTask('lftpsync', 0)
      Write-Host 'Removed the scheduled task of lftpsync.'
    } else {
      Write-Host "The scheduled task of lftpsync is not of this folder and stays. It runs: $path"
    }
  } catch {
    Write-Left "The scheduled task of lftpsync could not be removed: $($_.Exception.GetBaseException().Message)"
  }
}

try {
  [IO.File]::WriteAllText([IO.Path]::Combine($system, $marker), '')
} catch {
  Write-Host "Nothing was done, because nothing can be written in $system"
  exit 1
}
try {
  $result = 0
  if (Get-OwnProcess | Where-Object { $_.Name -in 'lftp', 'WinSCP' }) {
    Write-Host -NoNewline 'lftp or WinSCP is running, and closing it cuts off a download. Close everything? [y|n]: '
    if ([Console]::In.ReadLine() -notmatch '^\s*y(es)?\s*$') { $result = 2 }
    Write-Host ''
  }
  if ($result) {
    Write-Host 'Nothing was closed or removed.'
  } else {
    # Before the programs, so that it cannot start one meanwhile
    if ($env:LFTP4WIN_TASK) { Remove-SyncTask }
    Close-Program
    $own = @(Get-OwnProcess | ForEach-Object { $_.Name } | Sort-Object -Unique)
    $open = @($own | Where-Object { $_ -in $editors })
    $other = @($own | Where-Object { $_ -notin $editors })
    if ($open) { Write-Left "Still open: $($open -join ', '). Save your work and close it, then run this file again." }
    if ($other) { Write-Left "Still running: $($other -join ', '). Right-click this file and choose `"Run as administrator`" to close it." }
    # One that was started as administrator may not say where it runs from
    $hidden = @(Get-CimInstance Win32_Process -Property Name, ExecutablePath | Where-Object {
      -not $_.ExecutablePath -and $_.Name -in 'WinSCP.exe', 'lftp.exe', 'bash.exe', 'mintty.exe', 'ConEmu64.exe', 'kageant.exe', 'notepad++.exe'
    } | ForEach-Object { $_.Name } | Sort-Object -Unique)
    if ($hidden) { Write-Left "Also running: $($hidden -join ', '). Windows does not say from where. If it is from this folder, run this file as administrator." }
    # A command that was forced to close leaves these, and they hold a password
    if (-not $other) { foreach ($file in 'home\lftpvar.txt', 'system\tmp\.password') { [IO.File]::Delete([IO.Path]::Combine($base, $file)) } }
    Remove-RegistryValue
    if ($script:left) {
      $result = 1
    } elseif ($env:LFTP4WIN_TASK) {
      Write-Host 'Done. Nothing of this folder is left in Windows. Delete the folder to finish. Your keys, passwords and downloads may be in it.'
    } else {
      Write-Host 'Done. Nothing of this folder is running.'
    }
  }
} finally {
  [IO.File]::Delete([IO.Path]::Combine($system, $marker))
}
exit $result
