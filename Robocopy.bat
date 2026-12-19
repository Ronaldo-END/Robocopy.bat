@echo off
setlocal DisableDelayedExpansion
title Robocopy - Migracao de Arquivos
cls
echo ==========================================
echo       ROBOCOPY - MIGRACAO DE ARQUIVOS
echo ==========================================
echo.
set "origem="
set "destino="
set /p "origem=Digite o caminho de origem: "
set /p "destino=Digite o caminho de destino: "
set "origem=%origem:"=%"
set "destino=%destino:"=%"
if not defined origem goto invalido
if not defined destino goto invalido
if not exist "%origem%\." goto invalido
for %%I in ("%origem%\.") do set "origem=%%~fI"
for %%I in ("%destino%\.") do set "destino=%%~fI"
if /i "%origem%"=="%destino%" goto invalido
echo.
echo Origem:  "%origem%"
echo Destino: "%destino%"
echo Threads: 32
choice /c SN /n /m "Iniciar transferencia? (S/N): "
if errorlevel 2 goto cancelado
set "logs=%LOCALAPPDATA%\RobocopyLogs"
if not exist "%logs%\." mkdir "%logs%"
if not exist "%logs%\." goto logerro
:novolog
set "log=%logs%\Migracao_%RANDOM%_%RANDOM%.txt"
if exist "%log%" goto novolog
robocopy "%origem%\." "%destino%\." /E /Z /MT:32 /R:2 /W:2 /XJ /COPY:DAT /DCOPY:DAT /XD "$RECYCLE.BIN" /ETA /TEE /LOG:"%log%"
set "codigo=%ERRORLEVEL%"
echo.
if %codigo% GEQ 8 (
    echo TRANSFERENCIA FINALIZADA COM ERROS.
    echo Confira o relatorio.
) else (
    echo TRANSFERENCIA FINALIZADA SEM FALHAS DE COPIA.
)
echo Codigo de retorno: %codigo%
echo Relatorio: "%log%"
pause
exit /b %codigo%
:invalido
echo ERRO: Origem inexistente ou caminhos invalidos.
pause
exit /b 16
:logerro
echo ERRO: Nao foi possivel criar a pasta de relatorios.
pause
exit /b 16
:cancelado
echo Operacao cancelada.
pause
exit /b 0
