# Asks the local Ollama model for a routine draft and prints only its answer. Exit code 1 means no usable answer.
#   powershell -ExecutionPolicy Bypass -File tools/ask-local.ps1 -Prompt "..." [-FilePath one\file.sqf]
#   powershell -ExecutionPolicy Bypass -File tools/ask-local.ps1 -Unload      frees the graphics card's memory
param([string]$Prompt, [string]$FilePath, [string]$Model = 'qwen3:14b', [switch]$Unload)
$ErrorActionPreference = 'Stop'
$url = 'http://localhost:11434/api/generate'
function Send-Ollama($body, $seconds) {
    $bytes = [Text.Encoding]::UTF8.GetBytes(($body | ConvertTo-Json -Depth 5 -Compress))
    Invoke-RestMethod $url -Method Post -ContentType 'application/json; charset=utf-8' -Body $bytes -TimeoutSec $seconds
}
function Stop-WithError($text) { [Console]::Error.WriteLine("ask-local: $text"); exit 1 }

if ($Unload) {
    if (-not (Get-NetTCPConnection -LocalPort 11434 -State Listen -ErrorAction SilentlyContinue)) { 'Ollama is not running: nothing to unload.'; exit 0 }
    try { $null = Send-Ollama @{ model = $Model; keep_alive = 0 } 30 } catch { Stop-WithError "could not unload ${Model}: $($_.Exception.Message)" }
    "$Model unloaded."; exit 0
}
if (-not $Prompt) { Stop-WithError 'give a -Prompt, or -Unload' }
if ($FilePath) {
    if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) { Stop-WithError "not a single file: $FilePath" }
    $text = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $FilePath).ProviderPath)
    $Prompt = ($Prompt, '', "File $(Split-Path -Leaf $FilePath):", '```', $text, '```') -join "`n"
}
# about 3 characters a token: beyond this Ollama would quietly drop the start of the text
if ($Prompt.Length -gt 80000) { Stop-WithError "too long for the local model ($($Prompt.Length) characters)" }
try {
    # think = false: its thinking would use up most of the 90 seconds
    $answer = Send-Ollama @{ model = $Model; prompt = $Prompt; stream = $false; think = $false; keep_alive = '5m'; options = @{ num_ctx = 32768 } } 90
} catch { Stop-WithError "no answer from $Model (is Ollama running?): $($_.Exception.Message)" }
if (-not $answer.response) { Stop-WithError 'empty answer' }
[Console]::OutputEncoding = New-Object Text.UTF8Encoding $false
$answer.response.Trim()
