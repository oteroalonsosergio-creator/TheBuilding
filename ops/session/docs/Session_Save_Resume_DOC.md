# Session Save/Resume â€” Hito

## Resumen del hito Session Save/Resume
Este hito establece las bases de persistencia y trazabilidad operacional.
- **tb_save.ps1**: Genera un pack de estado, calcula el manifest SHA256 y registra la operaciÃ³n.
- **tb_resume.ps1**: Permite recuperar el estado anterior desde el manifest de sesiÃ³n.
- **FAILDUMP**: Protege contra persistencias no deseadas de datos sensibles identificados en patterns.

## Fuentes de verdad
- **TB_STATUS.md**: Estado global del sistema y fase actual.
- **QA_ADDENDUM_AC_MAPPING.md**: Referencia canÃ³nica para validaciÃ³n cruzada entre requisitos y resultados QA.
- **audit.log**: Fuente de verdad histÃ³rica para auditorÃ­a (append-only).

## Seguridad y riesgos mitigados
- **Privacidad**: Los patrones en faildump.txt actÃºan como disparadores de ðŸ•¶ï¸ REDACTED.
- **Integridad**: Cada guardado incluye un SHA256 verificado.
- **Aislamiento**: NETWORK_EGRESS=DENIED garantiza que ningÃºn dato sale del entorno.
- **Permisos**: Escritura confinada a ops\session\**.
