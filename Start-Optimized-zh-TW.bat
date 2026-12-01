@echo off
setlocal DisableDelayedExpansion
set "AZUR_OPTIMIZER_LANGUAGE=zh-TW"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\Menu.ps1" %*
exit /b %errorlevel%
