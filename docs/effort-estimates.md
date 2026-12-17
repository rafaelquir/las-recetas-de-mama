# Estimaciones por modalidad de desarrollo

## Alcance y método

Las bandas son trabajo restante **desde el estado posterior a Fase 01B.2**. Los 49 archivos documentales, el commit inicial y el remoto privado ya existen; no se vuelven a contar como trabajo futuro. Se agregan: F01B decisiones técnicas aún abiertas, Fase 01C sandbox (40–80 h), Fase 02 scaffold/CI (34–63 h), MVP (244–392 h), V1 (184–334 h) y evolución futura (220–440 h). Los conteos detallados están en `PLANIFICACION.md`.

No se aplica un multiplicador de productividad por usar IA. Las horas humanas y de ejecución de agentes son relojes separados; el agente puede trabajar en paralelo, y su tiempo no se resta automáticamente de la carga humana.

| Alcance desde hoy | Tradicional: horas humanas | Asistido: horas humanas | Asistido: horas de ejecución de agentes | Agent First: horas humanas | Agent First: horas de ejecución de agentes |
|---|---:|---:|---:|---:|---:|
| MVP | 336–571 | 336–571 | 40–120 | 348–601 | 40–120 |
| Versión 1.0 | 520–905 | 520–905 | 80–220 | 540–950 | 80–220 |
| Producto completo | 740–1,345 | 740–1,345 | 120–320 | 770–1,415 | 120–320 |

Las horas humanas en el escenario asistido se mantienen deliberadamente iguales al baseline hasta tener datos reales; no se promete ahorro. Agent First suma tiempo formativo estimado de 12–30 h para el MVP, 20–45 h acumuladas para V1 y 30–70 h para el producto completo, además del baseline humano. Los rangos de ejecución del agente son una previsión de horas de sesiones acotadas para scaffolding, borradores y pruebas asistidas; incertidumbre alta y recalibración obligatoria tras las primeras dos tareas.

## Revisión y pruebas incluidas

Estos rangos son **subconjuntos de las horas humanas anteriores**, no horas adicionales:

| Alcance | Revisión tradicional | QA/pruebas tradicional | Revisión asistida / Agent First | QA/pruebas asistida / Agent First |
|---|---:|---:|---:|---:|
| MVP | 40–80 h | 50–85 h | 60–100 h | 60–100 h |
| V1 acumulada | 60–120 h | 80–140 h | 90–160 h | 90–160 h |
| Producto completo | 90–170 h | 120–210 h | 130–230 h | 130–230 h |

La parte formativa de Agent First está incluida en su banda de horas humanas. Las pruebas deben observar salida, autorización, estado persistido y restauración según cada historia; el texto producido por IA no es evidencia.

## Calendario por dedicación humana

Semanas laborales = horas humanas / (horas por día × 5 días). Se excluyen feriados, espera de terceros, cambios de alcance y tiempo bloqueado. Las horas de agente no se suman al calendario porque pueden solaparse; si el agente debe esperar revisión humana, la ruta crítica la fija esa revisión.

| Escenario | Alcance | 2 h/día | 4 h/día | 8 h/día |
|---|---|---:|---:|---:|
| Tradicional | MVP | 33.6–57.1 sem | 16.8–28.6 sem | 8.4–14.3 sem |
| Tradicional | V1 | 52–90.5 sem | 26–45.3 sem | 13–22.6 sem |
| Tradicional | Completo | 74–134.5 sem | 37–67.3 sem | 18.5–33.6 sem |
| Asistido | MVP | 33.6–57.1 sem | 16.8–28.6 sem | 8.4–14.3 sem |
| Asistido | V1 | 52–90.5 sem | 26–45.3 sem | 13–22.6 sem |
| Asistido | Completo | 74–134.5 sem | 37–67.3 sem | 18.5–33.6 sem |
| Agent First | MVP | 34.8–60.1 sem | 17.4–30.1 sem | 8.7–15 sem |
| Agent First | V1 | 54–95 sem | 27–47.5 sem | 13.5–23.8 sem |
| Agent First | Completo | 77–141.5 sem | 38.5–70.8 sem | 19.3–35.4 sem |

## Dependencias, riesgos e incertidumbre

- La fase 01C depende de validar el entorno de desarrollo y obtener autorización específica para sus cambios; ninguna estimación supone que se modifiquen servicios ajenos.
- UI, versiones compatibles, SQL aislado e IdP se cierran antes del scaffold.
- La estimación de sandbox presupone un entorno Docker existente y sin contratación; si requiere proveedor/VM adicional, hay que reestimar.
- Una integración cloud está incluida en V1; cada proveedor adicional requiere aproximadamente 40–80 h, según API, OAuth y pruebas de revocación.
- OCR manuscrito, exactitud lingüística, duplicados y búsqueda semántica son fuentes principales de variación.
- Los agentes pueden producir código incorrecto, dependencias incompatibles o pruebas incompletas; revisión humana y verificación funcional son obligatorias.
- No hay throughput observado de agente ni historial de ejecución del equipo. Las bandas de agente son capacidad de trabajo, no evidencia de ahorro. Reestimar con horas observadas después de dos tareas de extremo a extremo.
