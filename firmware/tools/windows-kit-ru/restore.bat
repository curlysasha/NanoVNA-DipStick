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
rem 0 or 10..20: the script ended and has waited for a key. Anything else (also a negative
rem code such as -196608 when PowerShell cannot start): say so and wait, never close silently
if %errorlevel% equ 0 exit /b 0
if %errorlevel% geq 10 if %errorlevel% leq 20 exit /b
chcp 65001 >nul
echo.
echo   Не удалось запустить PowerShell. Сфотографируйте это окно
echo   и напишите в Issues на GitHub.
pause
