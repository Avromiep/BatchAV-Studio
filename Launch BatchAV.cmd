@echo off
rem Launches BatchAV Studio without keeping a console window open.
start "" /min pwsh -NoProfile -NoLogo -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0BatchAV-GUI.ps1"
