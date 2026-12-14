@echo off
title iPod - Rodar App (Local)
cd /d "%~dp0"

echo.
echo =====================================
echo        RODANDO O IPOD LOCAL
echo =====================================
echo.
echo Garantindo suporte ao Windows Desktop...
call flutter config --enable-windows-desktop

echo.
echo Instalando dependencias...
call flutter pub get

if errorlevel 1 (
    echo.
    echo ERRO NO PUB GET.
    pause
    exit /b 1
)

echo.
echo Dispositivos disponiveis:
call flutter devices
echo.
echo -------------------------------------
echo  Quando o Flutter perguntar, escolha:
echo    ^> Windows  (testar no PC)
echo    ^> O celular (LG K10) - versao real
echo.
echo  Na primeira vez o app vai pedir para
echo  escolher a pasta das musicas:
echo    - No PC, abre na sua pasta Musicas
echo    - No celular, navegue ate a pasta
echo      dos MP3s
echo.
echo  Obs: Chrome nao funciona (nao le
echo  arquivo local).
echo -------------------------------------
echo.
call flutter run

pause
