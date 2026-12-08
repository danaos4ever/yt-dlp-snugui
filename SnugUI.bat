@echo off
rem Starts the yt-dlp download GUI (PowerShell 5.1, STA apartment)
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0SnugUI.ps1"