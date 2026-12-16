@echo off
rem Restore a backup: the work is done by tools\restore.ps1
if exist "%~dp0tools\restore.ps1" goto run
chcp 65001 >nul
echo.
echo   Архив не распакован.
echo.
echo   Закройте это окно, нажмите на архив правой кнопкой мыши,
echo   выберите "Извлечь все..." и запустите restore.bat
echo   уже из распакованной папки.
echo.
pause
exit /b 1
:run
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\restore.ps1" %*
