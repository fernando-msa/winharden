@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo Rodando auditoria winharden (somente leitura)...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0winharden.ps1" %*
echo.
pause
