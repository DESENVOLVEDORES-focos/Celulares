@echo off
title iPod - Rodar App (Local)
cd /d "%~dp0"

echo.
echo =====================================
echo        RODANDO O IPOD LOCAL
echo =====================================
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
echo    ^> O celular (LG K10) - recomendado
echo.
echo  IMPORTANTE no celular:
echo    1. Ative as Opcoes do Desenvolvedor
echo       (Ajustes ^> Sobre o telefone ^>
echo        Numero da compilacao - 7x)
echo    2. Ative a Depuracao USB
echo    3. Conecte o cabo e aceite a
echo       autorizacao na tela do celular
echo.
echo  Obs: Windows e Chrome nao funcionam
echo  bem pra este app (ele ler as pastas
echo  de musica do Android).
echo -------------------------------------
echo.
call flutter run

pause
