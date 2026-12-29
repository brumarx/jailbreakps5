@echo off
REM ==========================================================================
REM  ElNino PS5 host no Windows (substitui o Raspberry Pi).
REM  Rode como ADMINISTRADOR (precisa das portas 53 e 443).
REM  Clique com o botao direito neste arquivo > "Executar como administrador".
REM ==========================================================================
setlocal

REM >>> AJUSTE: IP deste PC na sua rede e o IP do seu roteador <<<
set ELNINO_IP=192.168.1.70
set ELNINO_UPSTREAM=192.168.1.1

where node >nul 2>nul
if errorlevel 1 (
  echo ERRO: Node.js nao encontrado. Instale em https://nodejs.org e tente de novo.
  pause
  exit /b 1
)

cd /d "%~dp0\..\elnino"
if not exist "certs\localhost.pem" (
  echo.
  echo ERRO: falta o certificado elnino\certs\localhost.pem
  echo Veja windows\README-windows.md secao "Certificado".
  pause
  exit /b 1
)

:loop
echo [start.bat] subindo ElNino (IP=%ELNINO_IP%)...
node tools\elnino-all.js
echo [start.bat] caiu; reiniciando em 3s... (feche a janela para parar)
timeout /t 3 /nobreak >nul
goto loop
