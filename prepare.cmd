@echo off
rem cmd.exe wrapper for prepare.ps1 (same script, same checks)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0prepare.ps1" %*
exit /b %ERRORLEVEL%
