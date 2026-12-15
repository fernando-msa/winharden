@echo off
chcp 65001 >nul
cd /d "%~dp0"
if exist ".git" ( echo Git ja configurado nesta pasta. ^& pause ^& exit /b 0 )
git --version >nul 2>nul || ( echo [ERRO] Git nao encontrado. Instale o Git for Windows. ^& pause ^& exit /b 1 )
git init -b main
git remote add origin https://github.com/fernando-msa/winharden.git
echo Buscando historico remoto...
git fetch origin 2>nul
git rev-parse --verify origin/main >nul 2>nul
if %errorlevel%==0 (
  git reset --mixed origin/main
  echo Historico do repo adotado. Os arquivos do winharden aparecem como alteracoes a enviar.
) else (
  echo Remoto vazio ou sem branch main. Seguindo como primeiro commit.
)
echo.
echo Pronto. Agora rode git-enviar.cmd para commitar e enviar ao GitHub.
pause
