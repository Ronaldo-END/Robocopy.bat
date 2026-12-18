Clear-Host
$Host.UI.RawUI.WindowTitle = "Robocopy - Migracao de Arquivos"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "       ROBOCOPY - MIGRACAO DE ARQUIVOS     " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Solicitar os caminhos
$origem = (Read-Host "Digite o caminho de origem").Trim().Trim('"')
$destino = (Read-Host "Digite o caminho de destino").Trim().Trim('"')

# Validar a origem
if (-not (Test-Path -LiteralPath $origem -PathType Container)) {
    Write-Host "ERRO: Pasta de origem nao encontrada!" -ForegroundColor Red
    Read-Host "Pressione ENTER para sair"
    exit
}

if ([string]::IsNullOrWhiteSpace($destino)) {
    Write-Host "ERRO: Destino invalido!" -ForegroundColor Red
    exit
}

# Confirmar a transferencia
Write-Host ""
Write-Host "==========================================" -ForegroundColor Yellow
Write-Host "Origem:  $origem"
Write-Host "Destino: $destino"
Write-Host "Threads: 32"
Write-Host "==========================================" -ForegroundColor Yellow

$confirmar = Read-Host "Iniciar transferencia? (S/N)"

if ($confirmar -ne "S") {
    Write-Host "Operacao cancelada." -ForegroundColor Yellow
    exit
}

# Criar pasta de logs
$pastaLogs = Join-Path $env:LOCALAPPDATA "RobocopyLogs"
New-Item -ItemType Directory -Path $pastaLogs -Force | Out-Null

$data = Get-Date -Format "yyyyMMdd_HHmmss"
$log = Join-Path $pastaLogs "Migracao_$data.txt"

# Iniciar Robocopy
robocopy $origem $destino /E /Z /MT:32 /R:2 /W:2 /XJ /COPY:DAT /DCOPY:DAT /XD '$RECYCLE.BIN' /ETA /TEE "/LOG:$log"

$codigo = $LASTEXITCODE

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan

if ($codigo -lt 8) {
    Write-Host "TRANSFERENCIA FINALIZADA SEM FALHAS DE COPIA" -ForegroundColor Green
} else {
    Write-Host "TRANSFERENCIA FINALIZADA COM ERROS!" -ForegroundColor Red
}

Write-Host "Codigo de retorno: $codigo"
Write-Host "Relatorio: $log"
Write-Host "==========================================" -ForegroundColor Cyan

Read-Host "Pressione ENTER para sair"