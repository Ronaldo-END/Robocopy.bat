$ErrorActionPreference = 'Stop'
$bat = (Resolve-Path "$PSScriptRoot\..\Robocopy.bat").Path
$root = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
$src = Join-Path $root 'source space'
$dst = Join-Path $root 'destination space'
function Assert($condition, $message) { if (-not $condition) { throw $message } }
function Invoke-Migration($source, $target, $answer='S') {
    $inputFile = Join-Path $root 'input.txt'
    @($source,$target,$answer,'') | Set-Content -LiteralPath $inputFile -Encoding Ascii
    $p = Start-Process cmd.exe -ArgumentList "/d /c call ""$bat""" -RedirectStandardInput $inputFile -NoNewWindow -PassThru
    if (-not $p.WaitForExit(120000)) { $p.Kill(); throw 'Test timed out' }
    return $p.ExitCode
}
try {
    New-Item -ItemType Directory -Path $src,$dst,"$src\AppData","$src\empty", (Join-Path $src '$RECYCLE.BIN') | Out-Null
    Set-Content "$src\AppData\data.txt" 'test'
    Set-Content "$src\hidden.txt" 'hidden'
    (Get-Item "$src\hidden.txt").Attributes = 'Hidden'
    Set-Content (Join-Path $src '$RECYCLE.BIN\skip.txt') 'skip'
    Set-Content "$dst\extra.txt" 'keep'
    $code = Invoke-Migration $src $dst
    Assert ($code -lt 8) "Copy failed: $code"
    Assert (Test-Path "$dst\AppData\data.txt") 'AppData missing'
    Assert ((Get-FileHash "$src\AppData\data.txt").Hash -eq (Get-FileHash "$dst\AppData\data.txt").Hash) 'Hash mismatch'
    Assert (Test-Path "$dst\hidden.txt") 'Hidden missing'
    Assert (Test-Path "$dst\empty") 'Empty directory missing'
    Assert (-not (Test-Path (Join-Path $dst '$RECYCLE.BIN'))) 'Recycle copied'
    Assert (Test-Path "$dst\extra.txt") 'Extra deleted'
    $code = Invoke-Migration $src $dst
    Assert ($code -eq 2 -or $code -eq 0) "Unexpected incremental code: $code"
    Set-Content "$src\AppData\data.txt" 'modified longer'
    Assert ((Invoke-Migration $src $dst) -lt 8) 'Update failed'
    Assert ((Get-FileHash "$src\AppData\data.txt").Hash -eq (Get-FileHash "$dst\AppData\data.txt").Hash) 'Update mismatch'
    Assert ((Invoke-Migration $src $src) -ge 8) 'Same path accepted'
    Assert ((Invoke-Migration $src "$src\child") -ge 8) 'Nested path accepted'
    Assert ((Invoke-Migration "$root\missing" $dst) -ge 8) 'Missing source accepted'
    Assert ((Invoke-Migration $src "$root\cancelled" 'N') -eq 0) 'Cancel failed'
    Assert (-not (Test-Path "$root\cancelled")) 'Cancel created destination'
    Assert (@(Get-ChildItem "$env:LOCALAPPDATA\RobocopyLogs" -Filter '*.txt').Count -gt 0) 'Logs missing'
    Write-Host 'Local migration smoke tests passed.'
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
