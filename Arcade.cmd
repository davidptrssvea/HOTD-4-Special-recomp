@echo off
setlocal DisableDelayedExpansion
if not defined RECOMPLAUNCHER_DATA exit /b 1
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if defined PROCESSOR_ARCHITEW6432 set "PS=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
set "HOTD4SP_DUMP_DIR="
"%PS%" -NoProfile -ExecutionPolicy Bypass -STA -File "%RECOMPLAUNCHER_DATA%\HOTD4SP-PC\HOTD4SP_Recomp\hotd4sp-launcher.ps1" -NoMenu
exit /b %ERRORLEVEL%
