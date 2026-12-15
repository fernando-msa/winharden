@echo off
chcp 65001 >nul
cd /d "%~dp0"
git rev-parse --is-inside-work-tree >nul 2>nul || ( echo [ERRO] Rode configurar-git.cmd primeiro. ^& pause ^& exit /b 1 )
set /p MSG="Mensagem do commit: "
if "%MSG%"=="" set MSG=update
git add -A
git commit -m "%MSG%"
git push -u origin HEAD
pause
