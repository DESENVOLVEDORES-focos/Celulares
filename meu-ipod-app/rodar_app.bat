@echo off
title SondAudioPlay - SAP Player
cd /d "%~dp0"

REM ==========================================================
REM Puxa atualizações do Git e reinicia com a versão nova.
REM Se este .bat mudou no pull, a segunda passada roda a
REM versão atualizada (sem confundir a janela).
REM ==========================================================
if "%Puxou%"=="1" goto DEPOIS
set "Puxou=1"
echo Atualizando codigo (git pull)...
git -c gc.auto=0 pull --ff-only & call "%~f0" & exit /b

:DEPOIS
set "Puxou="

REM ==========================================================
REM FLUTTER no PATH: encontra sozinho, sem colar "set".
REM ==========================================================
where flutter >nul 2>nul
if not errorlevel 1 goto TEM_FLUTTER

for /f "delims=" %%F in ('dir /s /b "%USERPROFILE%\Desktop\FLUTTER\flutter.bat" 2^>nul') do (
    set "PATH=%%~dpF;%PATH%"
    goto TEM_FLUTTER
)

for %%D in ("C:\flutter" "%USERPROFILE%\flutter" "D:\flutter" "C:\dev\flutter") do (
    if exist "%%~D\bin\flutter.bat" (
        set "PATH=%%~D\bin;%PATH%"
        goto TEM_FLUTTER
    )
)

echo.
echo ======================================
echo   FLUTTER NAO ENCONTRADO NESTE PC.
echo   Rode checar_flutter.bat pra ver
echo   onde ele esta instalado.
echo ======================================
echo.
pause
exit /b 1

:TEM_FLUTTER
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

REM ==========================================================
REM Build antigo (gerado com o nome anterior do executavel)?
REM Limpa UMA vez pra CMake regenerar com SondAudioPlay.
REM ==========================================================
set "LIMPARBUILD="
if exist "build\windows\x64\runner\Debug\meu_ipod_app.exe" set "LIMPARBUILD=1"
if exist "build\windows\x64\flutter\flutter_assemble.vcxproj" (
    findstr /c:"meu_ipod_app" "build\windows\x64\flutter\flutter_assemble.vcxproj" >nul 2>&1
    if not errorlevel 1 set "LIMPARBUILD=1"
)
if not defined LIMPARBUILD goto BUILD_NOVO
echo.
echo Build antigo detectado - limpando build\windows...
rmdir /s /q "build\windows"
:BUILD_NOVO

echo.
echo Dispositivos disponiveis:
call flutter devices
echo.
echo -------------------------------------
echo  Na primeira vez o app vai pedir a
echo  pasta das musicas: abre o dialogo
echo  do Windows - vale qualquer pasta,
echo  ate pen drive.
echo.
echo  Obs: Chrome nao funciona (nao le
echo  arquivo local).
echo -------------------------------------
echo.
call flutter run -d windows

pause
