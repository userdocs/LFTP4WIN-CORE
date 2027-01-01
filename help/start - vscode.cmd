@echo off
REM Its terminal is the bash of this install, which takes its home folder from HOME.
for %%I in ("%~dp0..") do set "HOME=%%~fI\home"
start ..\system\applications\VSCode\code.exe ..\
