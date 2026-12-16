@echo off
rem DipStick Lite installer: the work is done by tools\install.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\install.ps1" %*
