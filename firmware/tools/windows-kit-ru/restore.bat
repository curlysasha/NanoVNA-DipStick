@echo off
rem Restore a backup: the work is done by tools\restore.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\restore.ps1" %*
