@echo off
title Checar Flutter
cd /d "%~dp0"

echo ======================================
echo        DIAGNOSTICO DO FLUTTER
echo ======================================
echo.

echo [1] Procurando "flutter" no PATH do sistema...
where flutter >nul 2>nul
if not errorlevel 1 (
    echo   ^> Encontrado no PATH! Testando abaixo...
    set "FLUTTERCMD=flutter"
    goto TESTAR
)

echo   ^> Nao encontrado no PATH.
echo.

echo [2] Procurando em pastas comuns de instalacao...

REM Procura no Desktop\FLUTTER (qualquer versao).
for /d %%D in ("%USERPROFILE%\Desktop\FLUTTER\flutter_*") do (
    if exist "%%~D\bin\flutter.bat" (
        echo   ^> ENCONTRADO no Desktop: %%~D
        set "FLUTTERCMD=%%~D\bin\flutter.bat"
        goto TESTAR
    )
)

for %%D in (
    "C:\flutter"
    "C:\src\flutter"
    "%USERPROFILE%\flutter"
    "%USERPROFILE%\src\flutter"
    "D:\flutter"
    "C:\dev\flutter"
    "C:\tools\flutter"
) do (
    if exist "%%~D\bin\flutter.bat" (
        echo   ^> ENCONTRADO em: %%~D\bin\flutter.bat
        set "FLUTTERCMD=%%~D\bin\flutter.bat"
        goto TESTAR
    ) else (
        echo   - nao esta em %%~D
    )
)

echo.
echo ======================================
echo   FLUTTER NAO ENCONTRADO NESTE PC.
echo.
echo   Voce precisa instalar:
echo   1. Baixe o Flutter SDK (zip) em:
echo      https://docs.flutter.dev/get-started/install/windows
echo   2. Extraia o conteudo em C:\flutter
echo      (vai ficar C:\flutter\bin\flutter.bat)
echo   3. Adicione C:\flutter\bin ao PATH:
echo      Ajustes ^> Sistema ^> Sobre ^>
echo      Config. avancadas ^> Variaveis de
echo      ambiente ^> Path ^> Editar ^> Novo
echo   4. Feche e abra o cmd de novo e rode
echo      "flutter doctor"
echo ======================================
echo.
pause
exit /b 1

:TESTAR
echo.
echo [3] Versao do Flutter:
call %FLUTTERCMD% --version
echo.
echo [4] Relatorio geral (flutter doctor):
call %FLUTTERCMD% doctor
echo.
echo ======================================
echo  Copie TODO o texto acima e mande
echo  pra eu analisar.
echo ======================================
echo.
pause
