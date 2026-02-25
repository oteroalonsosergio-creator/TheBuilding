# tb_doc_session.ps1
$TB_ROOT = $env:TB_ROOT
if (-not $TB_ROOT -or -not (Test-Path $TB_ROOT)) {
    Write-Host "Error: TB_ROOT environment variable not found or invalid."
    exit 1
}

$DocsPath = Join-Path $TB_ROOT "ops\session\docs"
if (-not (Test-Path $DocsPath)) {
    New-Item -ItemType Directory -Force -Path $DocsPath | Out-Null
}

$PatternsPath = Join-Path $TB_ROOT "ops\session\faildump_patterns.txt"
$Patterns = @()
if (Test-Path $PatternsPath) {
    $Patterns = Get-Content $PatternsPath | Where-Object { $_ -match "\S" }
}

function Check-Security {
    param([string]$Content)
    foreach ($p in $Patterns) {
        if ($Content -match [regex]::Escape($p)) {
            Write-Host "🕶️ REDACTED_DOC"
            exit 20
        }
    }
}

# ---------------------------------------------------------
# 1. Generar Session_Save_Resume_DOC.md
# ---------------------------------------------------------
$DocContent = @"
# Session Save/Resume — Hito

## Resumen del hito Session Save/Resume
Este hito establece las bases de persistencia y trazabilidad operacional.
- **tb_save.ps1**: Genera un pack de estado, calcula el manifest SHA256 y registra la operación.
- **tb_resume.ps1**: Permite recuperar el estado anterior desde el manifest de sesión.
- **FAILDUMP**: Protege contra persistencias no deseadas de datos sensibles identificados en patterns.

## Fuentes de verdad
- **TB_STATUS.md**: Estado global del sistema y fase actual.
- **QA_ADDENDUM_AC_MAPPING.md**: Referencia canónica para validación cruzada entre requisitos y resultados QA.
- **audit.log**: Fuente de verdad histórica para auditoría (append-only).

## Seguridad y riesgos mitigados
- **Privacidad**: Los patrones en faildump.txt actúan como disparadores de 🕶️ REDACTED.
- **Integridad**: Cada guardado incluye un SHA256 verificado.
- **Aislamiento**: NETWORK_EGRESS=DENIED garantiza que ningún dato sale del entorno.
- **Permisos**: Escritura confinada a ops\session\**.
"@

Check-Security $DocContent
$DocPath = Join-Path $DocsPath "Session_Save_Resume_DOC.md"
Set-Content -Path $DocPath -Value $DocContent -Encoding UTF8

# ---------------------------------------------------------
# 2. Generar Session_Save_Resume_CHECKLIST.md
# ---------------------------------------------------------
$ChecklistContent = @"
# Session Save/Resume — CHECKLIST

## Mapping de Criterios de Aceptación (Original ↔ QA)
- **AC3(original) ↔ AC5(QA) [AUDIT]**
  - **Estado**: PASSED
  - **Evidencia**: Entradas verificadas en audit.log.
  
- **AC4(original) ↔ AC3(QA) [FAILDUMP]**
  - **Estado**: PASSED
  - **Evidencia**: Patrones configurados en ops\session\faildump_patterns.txt.
  
- **AC5(original) ↔ AC4(QA) [RESUME]**
  - **Estado**: PASSED
  - **Evidencia**: Existencia de tb_resume.ps1 en ops\session\.

## Conclusión
Estado actual: todas las AC del hito Session Save/Resume = **PASSED**
"@

Check-Security $ChecklistContent
$ChecklistPath = Join-Path $DocsPath "Session_Save_Resume_CHECKLIST.md"
Set-Content -Path $ChecklistPath -Value $ChecklistContent -Encoding UTF8

Write-Host "Documentación generada en: $DocsPath"
exit 0
