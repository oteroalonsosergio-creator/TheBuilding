$TB_ROOT = $env:TB_ROOT
$sessionDir = "$TB_ROOT\ops\session"
$packsDir = "$sessionDir\packs"
$auditLog = "$sessionDir\logs\audit.log"
$statusFile = "$TB_ROOT\TB_STATUS.md"

# 1. Validar existencia de TB_STATUS.md
if (-not (Test-Path $statusFile)) { 
    Write-Host "ERROR: No existe TB_STATUS.md en la raíz." -ForegroundColor Red
    exit 1 
}

# 2. FAILDUMP: Escaneo de Seguridad (MDs en la raíz)
$filesToPack = Get-ChildItem "$TB_ROOT\*.md"
$forbidden = "token=|password=|secret=|api_key="
$redacted = $false

foreach ($file in $filesToPack) {
    $content = Get-Content $file.FullName -Raw
    if ($content -match $forbidden) { $redacted = $true }
}

if ($redacted) {
    Write-Host "??? REDACTED" -ForegroundColor Yellow
    exit 10
}

# 3. Verificar NEXT_STEP obligatorio
$statusContent = Get-Content $statusFile -Raw
if ($statusContent -notmatch "NEXT_STEP: .+") {
    Write-Host "ERROR: TB_STATUS.md debe contener una línea 'NEXT_STEP: ...'" -ForegroundColor Red
    exit 1
}

# 4. Crear Pack
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$currentPackDir = New-Item -ItemType Directory -Path "$packsDir\pack_$timestamp" -Force

# 5. Generar Manifiesto y Copiar Archivos
$manifestContent = ""
foreach ($file in $filesToPack) {
    Copy-Item $file.FullName -Destination $currentPackDir.FullName
    $hash = (Get-FileHash $file.FullName -Algorithm SHA256).Hash
    $manifestContent += "$hash`t$($file.Name)`r`n"
}
$manifestPath = "$($currentPackDir.FullName)\manifest.txt"
Set-Content -Path $manifestPath -Value $manifestContent

# 6. Audit Log (Append-only)
$manifestHash = (Get-FileHash $manifestPath -Algorithm SHA256).Hash
$nextStepLine = ($statusContent -split "`n" | Select-String "NEXT_STEP:").ToString().Trim()
$logEntry = "$(Get-Date -Format 'yyyy-MM-ddTHH:mm:ssZ')`tSAVE`tpack=pack_$timestamp`tmanifest_sha256=$manifestHash`t$nextStepLine"
Add-Content -Path $auditLog -Value $logEntry

Write-Host "--- SAVE OK ---" -ForegroundColor Green
Write-Host "Pack: pack_$timestamp"
Write-Host "Audit: $auditLog"
