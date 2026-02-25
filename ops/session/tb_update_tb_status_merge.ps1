# tb_update_tb_status_merge.ps1
# Actualiza %TB_ROOT%\TB_STATUS.md con MERGE y referencias sin exponer secretos.

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Fail($msg) { Write-Host "ERROR: $msg" -ForegroundColor Red; exit 1 }

if (-not $env:TB_ROOT -or -not (Test-Path -LiteralPath $env:TB_ROOT)) {
  Fail "TB_ROOT no está definido o no existe. Define `$env:TB_ROOT y reintenta."
}

$tbRoot = (Resolve-Path -LiteralPath $env:TB_ROOT).Path
$statusPath = Join-Path $tbRoot "TB_STATUS.md"
if (-not (Test-Path -LiteralPath $statusPath)) {
  Fail "No existe TB_STATUS.md en: $tbRoot"
}

# Valores a escribir (sin secretos)
$today = Get-Date -Format "yyyy-MM-dd"
$currentPhase = "MVP - Session Save/Resume (QA PASS, SECURITY_OK) - $today"
$lastDecision = "merge"
$nextStep = "Post-merge: revisar hardening opcional (ACL append-only audit.log, RO packs, FAILDUMP sobre otros .md) y mantener ROUTERMASTER/ROADMAP actualizados."
$evidence = "EVIDENCE_REF: ops\session\QA_ADDENDUM_AC_MAPPING.md"

# Lee líneas existentes
$lines = Get-Content -LiteralPath $statusPath

function Upsert-Line([string[]]$arr, [string]$key, [string]$value) {
  $pattern = "^\s*$([regex]::Escape($key))\s*:\s*.*$"
  $idx = -1
  for ($i=0; $i -lt $arr.Count; $i++) {
    if ($arr[$i] -match $pattern) { $idx = $i; break }
  }
  $newLine = "$key: $value"
  if ($idx -ge 0) {
    $arr[$idx] = $newLine
  } else {
    # añadir al final con separador si el fichero no termina en línea vacía
    if ($arr.Count -gt 0 -and $arr[$arr.Count-1].Trim() -ne "") { $arr += "" }
    $arr += $newLine
  }
  return ,$arr
}

$lines = Upsert-Line $lines "CURRENT_PHASE" $currentPhase
$lines = Upsert-Line $lines "NEXT_STEP"     $nextStep
$lines = Upsert-Line $lines "LAST_DECISION" $lastDecision

# Añadir referencia a evidencia (no es clave estándar; lo ponemos como línea simple si no existe)
$evPattern = "^\s*EVIDENCE_REF\s*:\s*.*$"
if (-not ($lines | Where-Object { $_ -match $evPattern })) {
  $lines += ""
  $lines += $evidence
}

# Escribir de vuelta
$lines | Set-Content -LiteralPath $statusPath -Encoding UTF8

Write-Host "OK: TB_STATUS.md actualizado con MERGE." -ForegroundColor Green
Write-Host "Path: $statusPath"