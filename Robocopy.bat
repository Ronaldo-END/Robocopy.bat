@echo off
setlocal DisableDelayedExpansion
title Robocopy - Migracao 2.0
set "codigo=16"
echo Use conta autorizada com senha e permissoes de origem e destino.
echo Execute como administrador quando necessario.
echo Mantenha firewall, assinatura SMB e compartilhamento com senha ativos.
echo Prefira rede dedicada e confirme a identidade do computador remoto.
powershell -NoProfile -Command "if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { Write-Host 'AVISO: processo sem elevacao administrativa.' }"
set "origem="
set "destino="
set /p "origem=Digite o caminho de origem: "
set /p "destino=Digite o caminho de destino: "
rem Validate via environment variables, never interpolate user input into PowerShell code.
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; try { $p=@($env:origem,$env:destino); $n=@(foreach($v in $p){ if([string]::IsNullOrWhiteSpace($v)){throw 'Caminho vazio'}; $v=$v.Trim().Trim([char]34); if($v -ne $v.Trim() -or $v -notmatch '^(?:[A-Za-z]:\\|\\\\[^\\]+\\[^\\]+)' -or $v -match '[<>|?*'+[char]34+']'){throw 'Use caminho absoluto local ou UNC'}; [IO.Path]::GetFullPath($v).TrimEnd([char]92) }); if($n[0] -eq $n[1] -or $n[1].StartsWith($n[0]+'\',[StringComparison]::OrdinalIgnoreCase) -or $n[0].StartsWith($n[1]+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Pastas iguais ou sobrepostas'}; if(-not (Test-Path -LiteralPath ($n[0]+'\') -PathType Container)){throw 'Origem inacessivel'}; foreach($path in $n){$q=$path+'\'; while($q){if(Test-Path -LiteralPath $q){if((Get-Item -LiteralPath $q -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Caminho com ponto de reanalise'}}; $parent=Split-Path -Path $q -Parent; if($parent -eq $q){break}; $q=$parent}}; if(Test-Path -LiteralPath $n[1] -PathType Leaf){throw 'Destino e arquivo'} } catch { Write-Host $_; exit 16 }"
if errorlevel 1 goto fim
set "origem=%origem:"=%"
set "destino=%destino:"=%"
echo Origem: "%origem%"
echo Destino: "%destino%"
choice /c SN /n /m "Iniciar transferencia? (S/N): "
if errorlevel 2 goto cancelado
if not errorlevel 1 goto cancelado
rem Create destination and verify write access with a unique temporary file.
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; try {$d=$env:destino.Trim(); [IO.Directory]::CreateDirectory($d) | Out-Null; $f=Join-Path $d ([guid]::NewGuid().ToString()+'.tmp'); $h=[IO.File]::Open($f,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None); $h.Dispose(); [IO.File]::Delete($f)} catch {Write-Host $_; exit 16}"
if errorlevel 1 goto fim
set "logs=%LOCALAPPDATA%\RobocopyLogs"
if not exist "%logs%\." mkdir "%logs%"
if not exist "%logs%\." goto fim
:novolog
set "log=%logs%\Migracao_%RANDOM%_%RANDOM%.txt"
if exist "%log%" goto novolog
robocopy "%origem%\." "%destino%\." /E /Z /MT:32 /R:2 /W:2 /XJ /COPY:DAT /DCOPY:DAT /XD "$RECYCLE.BIN" /ETA /TEE /LOG:"%log%"
set "codigo=%ERRORLEVEL%"
echo Codigo Robocopy: %codigo%
echo Relatorio: "%log%"
if %codigo% GEQ 8 (echo FALHAS DE COPIA. Confira o relatorio.) else (echo Sem falhas de copia reportadas. Confira divergencias e arquivos.)
goto fim
:cancelado
set "codigo=0"
echo Operacao cancelada.
:fim
echo.
echo CHECKLIST FINAL DE SEGURANCA
echo Confira arquivos e relatorios antes de apagar a origem.
echo Reative compartilhamento protegido por senha se foi desativado.
echo Remova compartilhamentos temporarios e encerre conexoes SMB utilizadas.
echo Restaure permissoes, firewall, politicas SMB e IP se foram alterados.
echo Proteja os logs, pois podem conter nomes de arquivos pessoais.
pause
exit /b %codigo%
