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
echo [2] Procurando o flutter.bat nas pastas conhecidas...

REM O zip do Flutter gera uma subpasta "flutter" por dentro,
REM entao procuramos o flutter.bat em qualquer nivel de profundidade.
for /f "delims=" %%F in ('dir /s /b "%USERPROFILE%\Desktop\FLUTTER\flutter.bat" 2^>nul') do (
    echo   ^> ENCONTRADO em: %%F
    set "FLUTTERCMD=%%F"
    goto TESTAR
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

REM Fallback: Downloads e o resto do Desktop (extracao pode ter ido pra la).
for /f "delims=" %%F in ('dir /s /b "%USERPROFILE%\Downloads\flutter.bat" 2^>nul') do (
    echo   ^> ENCONTRADO em Downloads: %%F
    set "FLUTTERCMD=%%F"
    goto TESTAR
)
for /f "delims=" %%F in ('dir /s /b "%USERPROFILE%\Desktop\flutter.bat" 2^>nul') do (
    echo   ^> ENCONTRADO no Desktop: %%F
    set "FLUTTERCMD=%%F"
    goto TESTAR
)

echo.
echo ======================================
echo   FLUTTER NAO ENCONTRADO NESTE PC.
echo.
echo   Voce precisa instalar:
echo   1. Baixe o Flutter SDK (zip) em:
echo      https://docs.flutter.dev/get-started/install/windows
echo   2. Extraia o zip numa pasta sem espacos
echo      (o zip gera uma subpasta "flutter"
echo      com o bin\flutter.bat la dentro)
echo   3. Adicione ...\flutter\bin ao PATH:
echo      Ajustes ^> Sistema ^> Sobre ^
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
