# IA OFFLINE - descarga KoboldCpp y los modelos desde fuentes oficiales y verifica el SHA256.
# Uso:  DESCARGAR_TODO.bat            (todo, unos 44 GB)
#       DESCARGAR_TODO.bat qwen4b     (solo esos; nombres: kobold gemma gptoss qwen9b nemotron qwen4b)
param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Solo)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
New-Item -ItemType Directory -Force -Path (Join-Path $root 'modelos') | Out-Null

$items = @(
 @{k='kobold';   f='koboldcpp.exe'; gb=0.7;  sha='2307290b5dd7d8a2c37975344627a10af892393c8dcf9a565ebe49b3e4406847'
   url='https://github.com/LostRuins/koboldcpp/releases/download/v1.126.2/koboldcpp.exe'},
 @{k='gemma';    f='modelos\gemma-4-26B-A4B-it-UD-Q4_K_M.gguf'; gb=17.0; sha='f2c28b3dc4776931ac6f879e11f203dec637ea0f14267a86ec8f6165f63f293f'
   url='https://huggingface.co/unsloth/gemma-4-26B-A4B-it-GGUF/resolve/main/gemma-4-26B-A4B-it-UD-Q4_K_M.gguf'},
 @{k='gptoss';   f='modelos\gpt-oss-20b-MXFP4.gguf'; gb=12.1; sha='27cd6c432c7672cb812a92f611cf3ba7bbc35928262bb1e1253ff4ee6ae35901'
   url='https://huggingface.co/ggml-org/gpt-oss-20b-GGUF/resolve/main/gpt-oss-20b-MXFP4.gguf'},
 @{k='qwen9b';   f='modelos\Qwen3.5-9B-Q4_K_M.gguf'; gb=5.7; sha='03b74727a860a56338e042c4420bb3f04b2fec5734175f4cb9fa853daf52b7e8'
   url='https://huggingface.co/unsloth/Qwen3.5-9B-GGUF/resolve/main/Qwen3.5-9B-Q4_K_M.gguf'},
 @{k='nemotron'; f='modelos\Nemotron-3.5-Bolt-E4B-Q4_K_M.gguf'; gb=6.2; sha='813360d24b7a366bd376f6ad479d4064d33c00568a9ca69eee514832f31f6514'
   url='https://huggingface.co/nvidia/NVIDIA-Nemotron-3.5-Bolt-E4B-4GB/resolve/main/Nemotron-3.5-Bolt-E4B-Q4_K_M.gguf'},
 @{k='qwen4b';   f='modelos\Qwen3.5-4B-Q4_K_M.gguf'; gb=2.7; sha='00fe7986ff5f6b463e62455821146049db6f9313603938a70800d1fb69ef11a4'
   url='https://huggingface.co/unsloth/Qwen3.5-4B-GGUF/resolve/main/Qwen3.5-4B-Q4_K_M.gguf'}
)
if ($Solo -and $Solo.Count -gt 0) { $items = @($items | Where-Object { $Solo -contains $_.k }) }
if ($items.Count -eq 0) { Write-Host 'Nombre no valido. Usa: kobold gemma gptoss qwen9b nemotron qwen4b'; exit 1 }

$need = ($items | ForEach-Object { $_.gb } | Measure-Object -Sum).Sum
$drive = (Get-Item $root).PSDrive
$free = [math]::Round($drive.Free / 1GB, 1)
Write-Host ("Hace falta aprox. {0} GB y hay {1} GB libres en {2}:" -f $need, $free, $drive.Name)
if ($free -lt $need) { Write-Host 'No hay espacio suficiente en esta unidad.'; exit 1 }
$fs = (Get-Volume -DriveLetter $drive.Name -ErrorAction SilentlyContinue).FileSystem
if ($fs -eq 'FAT32' -and $need -gt 1) { Write-Host 'ERROR: la unidad es FAT32 y no admite archivos de mas de 4 GB. Formatea en exFAT (ver README).'; exit 1 }

function Get-Sha($p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLower() }
$fallos = @()
foreach ($it in $items) {
  $dest = Join-Path $root $it.f
  if ((Test-Path -LiteralPath $dest) -and ((Get-Sha $dest) -eq $it.sha)) { Write-Host "[OK ya estaba] $($it.f)"; continue }
  $ok = $false
  for ($try = 1; $try -le 3 -and -not $ok; $try++) {
    Write-Host "[Descargando $try/3] $($it.f)"
    & curl.exe -L --fail --retry 5 --retry-delay 5 -C - -o $dest $it.url
    if ($LASTEXITCODE -ne 0) { Write-Host "  curl devolvio error $LASTEXITCODE"; continue }
    if ((Get-Sha $dest) -eq $it.sha) { $ok = $true; Write-Host "[OK SHA256] $($it.f)" }
    else { Write-Host '  SHA256 NO coincide, borro y reintento'; Remove-Item -LiteralPath $dest -Force }
  }
  if (-not $ok) { $fallos += $it.f }
}
Write-Host ''
if ($fallos.Count -eq 0) { Write-Host 'TODO CORRECTO. Ya puedes usar MENU.bat' } else { Write-Host 'FALLARON: ' ($fallos -join ', '); exit 1 }
