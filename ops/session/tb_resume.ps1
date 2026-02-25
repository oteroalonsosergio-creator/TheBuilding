# tb_resume.ps1 - Versión Parcheada
$TB_ROOT = $env:TB_ROOT

# 1. Validar entorno
if (-not $TB_ROOT -or -not (Test-Path $TB_ROOT)) {
    Write-Host "ERROR: TB_ROOT no está configurado o el path no existe." -ForegroundColor Red
    exit 1
}

$packsDir = Join-Path $TB_ROOT "ops\session\packs"

# 2. Buscar el último pack
$lastPack = Get-ChildItem -Path $packsDir -Directory | Sort-Object CreationTime -Descending | Select-Object -First 1

if (-not $lastPack) {
    Write-Host "ERROR: No se encontraron packs en $packsDir" -ForegroundColor Red
    exit 1
}

# 3. Protección Path Traversal & Validación de pertenencia
$resolvedPackPath = Resolve-Path $lastPack.FullName
$resolvedPacksDir = Resolve-Path $packsDir
if (-not $resolvedPackPath.Path.StartsWith($resolvedPacksDir.Path)) {
    Write-Host "ERROR: Intento de Path Traversal detectado o ruta fuera de packs." -ForegroundColor Red
    exit 1
}

# 4. Leer NEXT_STEP
$statusInPack = Join-Path $lastPack.FullName "TB_STATUS.md"
if (Test-Path $statusInPack) {
    $nextStepLine = Get-Content $statusInPack | Select-String "NEXT_STEP:"
    if ($nextStepLine) {
        $cleanStep = $nextStepLine.ToString().Trim()
        
        # 5. Escanear contra faildump_patterns.txt
        $patternsPath = Join-Path $TB_ROOT "ops\session\faildump_patterns.txt"
        $isSecret = $false
        if (Test-Path $patternsPath) {
            $patterns = Get-Content $patternsPath | Where-Object { $_ -match "\S" -and -not $_.StartsWith("#") }
            foreach ($p in $patterns) {
                try {
                    if ($cleanStep -match $p) {
                        $isSecret = $true
                        break
                    }
                } catch {
                     if ($cleanStep.Contains($p)) {
                        $isSecret = $true
                        break
                     }
                }
            }
        }

        if ($isSecret) {
            $cleanStep = "REDACTED"
        }

        # 6. Guardar resultado
        $outputPath = Join-Path $lastPack.FullName "resume_out.txt"
        Set-Content -Path $outputPath -Value $cleanStep -Encoding UTF8

        # 7. Salida
        Write-Host "`n--- RESUME EXITOSO ---" -ForegroundColor Green
        Write-Host "Pack: $($lastPack.Name)"
        Write-Host "NEXT_STEP: $cleanStep" -ForegroundColor Cyan

        # 8. Consentimiento para el portapapeles
        if ($cleanStep -ne "REDACTED") {
            if ($env:ANTIGRAVITY_AUTO_COPY -eq "true") {
                $cleanStep | Set-Clipboard -ErrorAction SilentlyContinue
                Write-Host "(Copiado al portapapeles)" -ForegroundColor Gray
            } else {
                Write-Host "Aviso: Consentimiento requerido para copiar al portapapeles (omitido en ejecución no interactiva)." -ForegroundColor Gray
            }
        }
    } else {
        Write-Host "ERROR: NEXT_STEP no encontrado en $statusInPack" -ForegroundColor Red
    }
} else {
    Write-Host "ERROR: TB_STATUS.md no existe en el pack." -ForegroundColor Red
}
