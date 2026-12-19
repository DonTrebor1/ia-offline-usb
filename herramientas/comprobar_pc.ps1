# IA OFFLINE - detecta grafica, VRAM y RAM y recomienda modelo
$ErrorActionPreference = 'SilentlyContinue'

$ramGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)

# Leer graficas y VRAM real desde el registro (Win32_VideoController se queda en 4 GB)
$gpus = @()
$base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
Get-ChildItem $base | Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
    $p = Get-ItemProperty $_.PSPath
    $name = $p.DriverDesc
    if (-not $name) { return }
    $mem = $p.'HardwareInformation.qwMemorySize'
    if (-not $mem) {
        $m = $p.'HardwareInformation.MemorySize'
        if ($m -is [byte[]]) { $mem = [BitConverter]::ToUInt32($m, 0) } else { $mem = $m }
    }
    if (-not $mem) { $mem = 0 }
    $gpus += [pscustomobject]@{ Nombre = $name; VRAM = [math]::Round([double]$mem / 1GB, 1) }
}

# Si hay nvidia-smi, usar su dato (mas fiable)
$smi = Get-Command nvidia-smi
if ($smi) {
    $out = & nvidia-smi --query-gpu=name,memory.total --format=csv,noheader,nounits
    foreach ($line in $out) {
        $parts = $line.Split(',')
        if ($parts.Count -ge 2) {
            $n = $parts[0].Trim()
            $v = [math]::Round([double]$parts[1].Trim() / 1024, 1)
            $gpus = @($gpus | Where-Object { $_.Nombre -notmatch 'NVIDIA' })
            $gpus += [pscustomobject]@{ Nombre = $n; VRAM = $v }
        }
    }
}

# Grafica dedicada = NVIDIA, Radeon RX/Pro o Intel Arc con mas de 2 GB
$dedicadas = @($gpus | Where-Object {
    ($_.Nombre -match 'NVIDIA|GeForce|Quadro|RTX|Radeon RX|Radeon Pro|Arc') -and $_.VRAM -ge 2
} | Sort-Object VRAM -Descending)

Write-Host ''
Write-Host '=================================================='
Write-Host '            IA OFFLINE - COMPROBAR PC'
Write-Host '=================================================='
Write-Host ''
Write-Host ("RAM total: {0} GB" -f $ramGB)
Write-Host ''
Write-Host 'Graficas detectadas:'
if ($gpus.Count -eq 0) { Write-Host '  (ninguna detectada)' }
foreach ($g in $gpus) { Write-Host ("  - {0}  ({1} GB)" -f $g.Nombre, $g.VRAM) }
Write-Host ''
Write-Host '--------------------------------------------------'
Write-Host ' RECOMENDACION'
Write-Host '--------------------------------------------------'

if ($dedicadas.Count -gt 0) {
    $g = $dedicadas[0]
    $vram = $g.VRAM
    if ($g.Nombre -match 'NVIDIA|GeForce|Quadro|RTX') { $preset = 'CUDA' } else { $preset = 'Vulkan' }
    Write-Host ("Grafica a usar: {0} ({1} GB)   Preset: {2}" -f $g.Nombre, $vram, $preset)
    Write-Host ''
    if ($vram -ge 15) {
        Write-Host 'MENU opcion 1: Gemma 4 26B A4B   (el mejor general)'
        Write-Host 'MENU opcion 2: GPT OSS 20B       (para programar)'
        Write-Host 'Contexto: 16384'
    } elseif ($vram -ge 11) {
        Write-Host 'MENU opcion 3: Qwen3.5 9B        (va fluido)'
        Write-Host 'MENU opcion 2: GPT OSS 20B       (posible, algo mas lento)'
        if ($ramGB -ge 32) { Write-Host 'MENU opcion 1: Gemma 4 26B A4B   (posible gracias a la RAM, mas lento)' }
        Write-Host 'Contexto: 8192'
    } elseif ($vram -ge 7) {
        Write-Host 'MENU opcion 3: Qwen3.5 9B'
        Write-Host 'MENU opcion 4: Nemotron Bolt     (mas rapido)'
        Write-Host 'Contexto: 8192'
    } elseif ($vram -ge 4) {
        Write-Host 'MENU opcion 4: Nemotron Bolt'
        Write-Host 'Alternativa: Qwen3.5 4B'
        Write-Host 'Contexto: 4096 - 8192'
    } else {
        Write-Host 'Grafica con poca memoria. Usa MENU opcion 5 (Qwen3.5 4B CPU).'
    }
    if ($preset -eq 'Vulkan') {
        Write-Host ''
        Write-Host 'OJO: no es NVIDIA. Las configs del MENU usan CUDA.'
        Write-Host 'Usa la opcion 6, elige el preset Vulkan y el modelo a mano.'
    }
} else {
    Write-Host 'Sin grafica dedicada: la IA ira por CPU (mas lenta).'
    Write-Host ''
    if ($ramGB -ge 16) {
        Write-Host 'MENU opcion 5: Qwen3.5 4B CPU'
        Write-Host 'Alternativa (opcion 6, preset CPU): Nemotron Bolt'
        Write-Host 'Contexto: 4096'
    } elseif ($ramGB -ge 8) {
        Write-Host 'MENU opcion 5: Qwen3.5 4B CPU, cerrando otros programas.'
        Write-Host 'Contexto: 4096 o menos'
    } else {
        Write-Host 'Menos de 8 GB de RAM: no recomendado.'
    }
}
Write-Host ''
Write-Host 'Mas detalles en README.txt, seccion 2.'
