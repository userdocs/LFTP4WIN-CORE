@echo off
setlocal
:: Closes the programs of this LFTP4WIN folder, and no others, and removes what they leave: values in the registry and files that hold a password.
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

# Whether this window belongs to a terminal of this folder. WinSCP only starts programs, and they stay when it closes.
function Test-OwnTerminal {
  $all = @{}
  foreach ($one in Get-CimInstance Win32_Process -Property ProcessId, ParentProcessId, Name, ExecutablePath, CreationDate) { $all[$one.ProcessId] = $one }
  $one = $all[[uint32]$PID]
  while ($one) {
    $parent = $all[$one.ParentProcessId]
    # Windows gives the number of a program that has ended to a new one
    if (-not $parent -or $parent.CreationDate -gt $one.CreationDate -or $parent.ProcessId -eq $one.ProcessId) { break }
    $one = $parent
    if ($one.Name -ne 'WinSCP.exe' -and (Test-Own $one.ExecutablePath)) { return $true }
  }
  $false
}

# An editor may hold work that is not saved, and what it saves of a file on a server is uploaded only while WinSCP runs.
function Test-Editor {
  $open = @(Get-OwnProcess | Where-Object { $_.Name -in $editors } | ForEach-Object { $_.Name } | Sort-Object -Unique)
  if ($open) { Write-Host "Save your work and close $($open -join ' and ') first, then run this file again." }
  [bool]$open
}

# Whether the user lets lftp and WinSCP be closed, if they run.
function Confirm-Close {
  if (-not (Get-OwnProcess | Where-Object { $_.Name -in 'lftp', 'WinSCP' })) { return $true }
  Write-Host 'lftp or WinSCP is running. Closing it cuts off a download or upload, and loses what is not saved in the editor of WinSCP.'
  Write-Host -NoNewline 'Close everything? [y|n]: '
  $answer = [Console]::In.ReadLine()
  Write-Host ''
  $answer -match '^\s*y(es)?\s*$'
}

function Close-Program {
  $own = @(Get-OwnProcess)
  if (-not $own) { return }
  Write-Host "Closing: $(($own.Name | Sort-Object -Unique) -join ', ')"
  # First the way a click on the cross does it
  $windows = @($own | Where-Object { $_.MainWindowHandle -ne 0 })
  foreach ($process in $windows) { try { $null = $process.CloseMainWindow() } catch { } }
  for ($i = 0; $i -lt 40 -and ($windows | Where-Object { -not $_.HasExited }); $i++) { Start-Sleep -Milliseconds 250 }
  # More than once, because one that is still running can start another. An editor that was opened meanwhile is not forced.
  for ($i = 0; $i -lt 10; $i++) {
    $own = @(Get-OwnProcess | Where-Object { $_.Name -notin $editors })
    if (-not $own) { break }
    foreach ($process in $own) { try { $process.Kill() } catch { } }
    Start-Sleep -Milliseconds 300
  }
  $own = @(Get-OwnProcess)
  if ($own) { Write-Left "Still running: $(($own.Name | Sort-Object -Unique) -join ', '). Close it yourself, or right-click this file and choose `"Run as administrator`"." }
}

# A command that was forced to close leaves these. The queue itself, jobs.sh, is the user's.
function Remove-PasswordFile {
  foreach ($name in 'home\lftpvar.txt', 'system\tmp\.password', 'system\scripts\queue\runjobs.sh') {
    $file = [IO.Path]::Combine($base, $name)
    try { if ([IO.File]::Exists($file)) { [IO.File]::Delete($file) } } catch { Write-Left "This file may hold a password and could not be deleted: $file" }
  }
}

function Remove-RegistryValue {
  $users = [Microsoft.Win32.RegistryKey]::OpenBaseKey('Users', 'Registry64')
  $machine = [Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine', 'Registry64')
  # Every user who is signed in, because one who starts this as administrator may be another than the one who used the folder
  $roots = @(foreach ($user in $users.GetSubKeyNames()) { try { $users.OpenSubKey($user) } catch { } }) + $machine
  foreach ($root in $roots) {
    # Cygwin writes the first at every start, and its setup wrote the others in installs from before
    foreach ($name in 'Installations', 'setup', 'setup\x86_64') {
      try { $key = $root.OpenSubKey("Software\Cygwin\$name") } catch { continue }
      if (-not $key) { continue }
      foreach ($value in $key.GetValueNames()) {
        if (-not (Test-System ("$($key.GetValue($value))" -replace '^\\\?\?\\UNC\\', '\\' -replace '^\\\?\?\\'))) { continue }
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
    try { $task = $folder.GetTask('lftpsync') } catch {
      if ($_.Exception.GetBaseException().HResult -eq 0x80070002) { return }
      throw
    }
    $path = @($task.Definition.Actions | ForEach-Object { "$($_.Path)".Trim('"') }) -join ', '
    if ($path -like '*\scripts\lftpsync.cmd' -and (Test-System ($path -replace '\\scripts\\lftpsync\.cmd$'))) {
      $folder.DeleteTask('lftpsync', 0)
      Write-Host 'Removed the scheduled task of lftpsync.'
    } elseif ([IO.File]::Exists($path)) {
      Write-Host "The scheduled task of lftpsync is not of this folder and stays. It runs: $path"
    } else {
      Write-Left "The scheduled task of lftpsync stays. It runs a file that is not there: $path"
      Write-Left 'If that was this folder, in another place or with another drive letter, delete the task with "5 - Optional - delete lftpsync task.cmd" in the folder automation.'
    }
  } catch {
    Write-Left "The scheduled task of lftpsync could not be removed: $($_.Exception.GetBaseException().Message)"
  }
}

try {
  # Windows deletes it when this program ends, also when it is cut off
  $hold = [IO.File]::Create([IO.Path]::Combine($system, $marker), 4096, [IO.FileOptions]::DeleteOnClose)
} catch {
  Write-Host "Nothing was done, because nothing can be written in the folder system: $($_.Exception.GetBaseException().Message)"
  exit 1
}
try {
  $result = 0
  if (Test-OwnTerminal) {
    Write-Host 'This window is part of LFTP4WIN and would be closed too. Start this file with a double-click in the Windows Explorer.'
    $result = 1
  } elseif (Test-Editor) {
    $result = 1
  } elseif (-not (Confirm-Close)) {
    $result = 2
  } elseif (Test-Editor) {
    # Opened while the question waited
    $result = 1
  }
  if ($result) {
    Write-Host 'Nothing was closed or removed.'
  } else {
    # Before the programs, so that it cannot start one meanwhile
    if ($env:LFTP4WIN_TASK) { Remove-SyncTask }
    Close-Program
    # One that was started as administrator may not say where it runs from
    $hidden = @(Get-CimInstance Win32_Process -Property Name, ExecutablePath | Where-Object {
      -not $_.ExecutablePath -and $_.Name -in 'WinSCP.exe', 'lftp.exe', 'bash.exe', 'mintty.exe', 'ConEmu64.exe', 'kageant.exe', 'notepad++.exe'
    } | ForEach-Object { $_.Name } | Sort-Object -Unique)
    if ($hidden) { Write-Left "Also running: $($hidden -join ', '). Windows does not say from where. If it is from this folder, run this file as administrator." }
    Remove-PasswordFile
    Remove-RegistryValue
    if ($script:left) {
      $result = 1
    } elseif ($env:LFTP4WIN_TASK) {
      Write-Host 'Done. Delete the folder to finish. Your keys, passwords, downloads and the unsaved text of Notepad++ may be in it.'
    } else {
      Write-Host 'Done. The programs of LFTP4WIN are closed. If Windows still finds the drive in use, something else has a file or folder there open.'
    }
  }
} finally {
  $hold.Dispose()
}
exit $result
