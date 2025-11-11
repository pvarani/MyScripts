@echo off
powershell.exe -noexit -NoProfile -ExecutionPolicy Bypass -File %~dpn0.ps1 %*
exit /b
