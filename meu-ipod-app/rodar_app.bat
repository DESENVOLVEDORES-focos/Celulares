@echo off
title iPod - Gerador e Inicializador

cd /d "%~dp0"

echo.
echo =====================================
echo       CONFIGURANDO BUCKETS
echo =====================================
echo.

call dart run ferramentas\buckets.dart

if errorlevel 1 (
    echo.
    echo ERRO NA CONFIGURACAO DOS BUCKETS.
    pause
    exit /b 1
)

echo.
echo =====================================
echo       ESCANEANDO E GERANDO JSON
echo =====================================
echo.

call dart run ferramentas\gerar_bibliotecas.dart

if errorlevel 1 (
    echo.
    echo ERRO AO GERAR AS BIBLIOTECAS.
    pause
    exit /b 1
)

echo.
echo =====================================
echo       ATUALIZANDO ASSETS
echo =====================================
echo.

call dart run ferramentas\atualizar_assets.dart

if errorlevel 1 (
    echo.
    echo ERRO AO ATUALIZAR OS ASSETS.
    pause
    exit /b 1
)

echo.
echo =====================================
echo        INICIANDO FAXINA DO IPOD
echo =====================================
echo.

echo Executando: flutter clean...
call flutter clean

if errorlevel 1 (
    echo.
    echo ERRO NO FLUTTER CLEAN.
    pause
    exit /b 1
)

echo.
echo Executando: flutter pub get...
call flutter pub get

if errorlevel 1 (
    echo.
    echo ERRO NO FLUTTER PUB GET.
    pause
    exit /b 1
)

echo.
echo =====================================
echo       LANCANDO APP NO DISPOSITIVO
echo =====================================
echo.

echo Iniciando o streaming online do iPod...
call flutter run

pause