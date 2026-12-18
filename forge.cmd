@echo off
rem Launches the algo-forge menu. Works from PowerShell (.\forge) and cmd (forge).
powershell -NoProfile -File "%~dp0scripts\forge.ps1" %*
