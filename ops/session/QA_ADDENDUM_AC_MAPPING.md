# QA Addendum — AC Mapping (Original ↔ QA Report)

Fecha: 2026-02-25
Objetivo: Eliminar ambigüedad de numeración AC entre definición original y reporte QA.

## AC original (fuente: chatGobierno / definición inicial)
- AC3 = audit.log append-only + contiene manifest_sha256 y NEXT_STEP
- AC4 = FAILDUMP (🕶️ REDACTED, sin pack nuevo, sin audit)
- AC5 = RESUME (resume_out.txt + stdout/clipboard)

## AC en reporte QA (fuente: chatVerifier)
- AC3 = FAILDUMP
- AC4 = RESUME
- AC5 = audit.log

## Mapping acordado (canónico para auditoría)
- AC3(original) ↔ AC5(QA)  [AUDIT]
- AC4(original) ↔ AC3(QA)  [FAILDUMP]
- AC5(original) ↔ AC4(QA)  [RESUME]

**ESTADO FINAL:** VALIDADO ✅
