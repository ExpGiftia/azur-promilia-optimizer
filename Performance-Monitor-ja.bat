@echo off
setlocal DisableDelayedExpansion
set "AZUR_OPTIMIZER_LANGUAGE=ja-JP"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\Performance-Diagnostics.ps1" %*
set "result=%errorlevel%"
if "%~1"=="" pause
exit /b %result%
