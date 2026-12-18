# Planificación

## Criterios

- Las horas son estimaciones iniciales de trabajo de una persona desarrolladora; no incluyen esperas de terceros, contratación, operación continua ni variaciones de alcance.
- Estado `completado` exige evidencia observable. F01A se considera completada cuando la validación estructural de esta entrega termina.
- Las funcionalidades de IA, OCR manuscrito y conectores dependen de pruebas de calidad, privacidad y coste; no se consideran entregadas por estar en el roadmap.

## Fase 01A — Fundación documental y arquitectónica

| ID | Descripción | Prioridad | Dependencias | Criterios de aceptación | Estimación | Estado | Evidencia |
|---|---|---|---|---|---:|---|---|
| F01A-01 | Documentar visión, requisitos, módulos, seguridad, importación, IA e infraestructura | P0 | Aprobación de esta fase | Índice enlazado; requisitos clasificados; no se presentan propuestas como hechos | 12–18 h | Completado | Documentos `docs/` y `SECURITY.md` |
| F01A-02 | Registrar decisiones y pendientes en 15 ADRs | P0 | F01A-01 | Cada ADR tiene estado, consecuencias y validaciones pendientes | 8–14 h | Completado | `docs/adr/001`–`015` |
| F01A-03 | Publicar roadmap y backlog con aceptación/estimaciones | P0 | F01A-01 | Tareas con IDs estables, prioridad, dependencias, horas, estado y evidencia | 5–8 h | Completado | `ROADMAP.md`, este plan |
| F01A-04 | Añadir convenciones de agentes, skills, contribución y formato | P1 | F01A-01 | AGENTS/SKILLS/CONTRIBUTING se enlazan y no contradicen seguridad | 3–5 h | Completado | Archivos raíz |
| F01A-05 | Revisar enlaces internos, secretos y estado Git | P0 | F01A-01–04 | Enlaces resuelven; no hay secretos; cambios son solo los autorizados | 2–4 h | Completado | Validación estructural y `git status` |

## Fase 01B — Resoluciones previas al scaffolding

| ID | Descripción | Prioridad | Dependencias | Criterios de aceptación | Estimación | Estado | Evidencia |
|---|---|---|---|---|---:|---|---|
| F01B-01 | Confirmar identidad GitHub y consultar el destino previo a crear | P0 | Autorización remota del propietario | Cuenta/destino cotejados; registrar código HTTP y no sobrescribir un repo existente | 1–2 h | Completado | Cuenta `rafaelquir`; preconsulta 404, seguida de creación confirmada |
| F01B-02 | Elegir Angular Material, Tailwind o ambos | P1 | Prototipo UI autorizado | Decisión de accesibilidad, tematización y coste documentada en ADR | 4–8 h | Pendiente | UI aún no existe |
| F01B-03 | Alinear Angular, TypeScript, Node y .NET/EF Core | P0 | Verificación de soporte oficial | Matriz compatible y versiones fijadas para cada entorno | 3–6 h | Pendiente | `ng` ausente; EF CLI global 8.0.10 |
| F01B-04 | Aprobar estrategia de SQL de desarrollo | P0 | Separación de otros sistemas | Instancia/base exclusiva de recetas, permisos mínimos y backup definidos | 3–6 h | Pendiente | No se ha aprobado una instancia para el producto |
| F01B-05 | Decidir proveedores OIDC iniciales | P1 | Política de usuarios/Workspace | Proveedor inicial, flujos, claims y salida de usuario documentados | 4–8 h | Pendiente | OIDC es dirección; proveedores no elegidos |
| F01B-06 | Resolver dirección de sandbox sin interferir con infraestructura compartida | P1 | F01B-01, autorización del propietario | Dirección por workspace con Compose local aprobada; aislamiento efectivo y operación se validan en F01C.2 | 4–8 h | Completado como dirección | Informe F01C.1 aceptado; implementación y pruebas continúan en F01C.2 |
| F01B-07 | Publicar y verificar el repositorio público | P0 | F01B-01 | Destino exacto y visibilidad pública confirmados por el propietario | 1–2 h | Completado | El propietario confirma `PUBLIC`; no se repiten auditorías históricas |
| F01B-08 | Mantener ramas de integración y el clon definitivo registrados | P0 | F01B-07, commit documental | Clon autorizado en `develop`, remoto correcto y HEAD inicial coincidente | 2–4 h | Completado | Checkout `develop` limpio en `834c73cc699fb20d3580d6f86389556b747649c8`; registrado en Orca |

## Fase 01C — Sandbox y entorno de desarrollo

Fase 01C.1 de análisis aceptada. Fase 01C.2 implementó el sandbox offline y Fase 01C.2.1 endurece su identidad, integridad, recovery y sincronización. No implica autorización para conectar SQL/Engram, abrir egress, usar credenciales personales ni modificar infraestructura global.
El checklist ampliado por Workspace está en [docs/phase-01c-sandbox-plan.md](docs/phase-01c-sandbox-plan.md).

| ID | Descripción | Prioridad | Dependencias | Criterios de aceptación | Estimación | Estado | Evidencia |
|---|---|---|---|---|---:|---|---|
| F01C-01 | Validar capacidad, modos Orca y límites del host | P0 | F01B-06 | Recursos, acceso, cuotas y riesgos revisados sin tocar infraestructura compartida | 4–8 h | Completado | Análisis F01C.1 aceptado; volver a medir antes/después del build |
| F01C-02 | Implementar un sandbox por Workspace/worktree | P0 | F01C-01, ADR-011 | Usuario no root, recursos limitados, red/mounts explícitos y sin Docker socket | 12–24 h | Parcial | Compose offline, fast-forward entre commits y aislamiento en dos workspaces probados; Orca pendiente |
| F01C-03 | Implementar persistencia y cachés por proyecto | P0 | F01C-02 | Código persiste al recrear; cachés separadas; eliminación conserva datos | 6–12 h | Parcial | SHA-256 persistió tras recreación; backup/restore no implementado |
| F01C-04 | Integrar OpenCode y evaluar MCP aislado | P1 | F01C-02/03 | OpenCode ejecutable sin credenciales; no montar HOME ni DB global | 6–12 h | Parcial | OpenCode probado sin auth; MCP global y otros agentes no instalados/conectados |
| F01C-05 | Validar barreras de seguridad y límites | P0 | F01C-02–04 | Pruebas reproducibles de filesystem, red y recursos | 8–16 h | Parcial | Un workspace pasó límites/no-red/no-puertos; aislamiento multi-workspace pendiente |
| F01C-06 | Documentar ciclo de vida y recuperación del sandbox | P1 | F01C-02–05 | Crear, detener, recrear y retirar sin pérdida involuntaria | 4–8 h | Parcial | Seed recovery no destructivo y operación documentados; backup/restore y Orca pendientes |

## Fase 02 — Monorepo ejecutable y automatización

| ID | Descripción | Prioridad | Dependencias | Criterios de aceptación | Estimación | Estado | Evidencia |
|---|---|---|---|---|---:|---|---|
| F02-01 | Crear esqueleto Angular standalone en `frontend/` | P0 | F01B-02/03, F01C-02 | Instalación reproducible, build y test mínimos dentro del entorno aprobado | 8–14 h | Pendiente | No se generó aplicación |
| F02-02 | Crear solución ASP.NET Core modular en `backend/` | P0 | F01B-03, ADR-002/003, F01C-02 | API inicia, OpenAPI habilitado, límites de módulo comprobables | 10–18 h | Pendiente | No se generó solución |
| F02-03 | Crear Compose de desarrollo con SQL aislado | P0 | F01B-04, F01C-02/03 | Servicios y volúmenes del proyecto separados; ningún socket Docker en agentes | 6–12 h | Pendiente | No hay Compose del producto |
| F02-04 | Crear flujos GitHub Actions | P1 | F01B-08, F02-01/02 | Build, lint y tests; secretos solo en configuración protegida | 5–10 h | Pendiente | `.github/workflows/` no existe |
| F02-05 | Establecer pruebas, análisis y documentación de desarrollo | P1 | F02-01/02 | Checks reproducibles y comandos documentados | 5–9 h | Pendiente | No hay runner de aplicación |

## MVP — primera versión utilizable

| ID | Historia / tarea | Prioridad | Dependencias | Criterios de aceptación | Estimación | Estado | Evidencia |
|---|---|---|---|---|---:|---|---|
| MVP-01 | Como visitante, puedo registrarme/autenticarme con OIDC | P0 | F01B-05, F02-02 | API valida identidad; frontend no es autoridad de acceso | 24–40 h | Pendiente | Sin Identity |
| MVP-02 | Como usuario, puedo crear un espacio personal y uno familiar | P0 | MVP-01 | Propietario y miembros aislados por autorización backend | 24–36 h | Pendiente | Sin Workspaces |
| MVP-03 | Como propietario, puedo invitar y retirar miembros | P0 | MVP-02 | Roles mínimos aplicados en cada operación | 20–36 h | Pendiente | Sin política de miembros |
| MVP-04 | Como usuario, puedo crear una receta manual | P0 | F02-01/02/03 | Título, ingredientes, cantidades, pasos y raciones se validan y persisten | 32–48 h | Pendiente | Primer flujo vertical; sin IA de pago requerida |
| MVP-05 | Como usuario, puedo editar y consultar mis recetas | P0 | MVP-04 | Autorización por Workspace y pruebas de actualización/lectura | 24–36 h | Pendiente | Sin API ni UI |
| MVP-06 | Como usuario, puedo buscar, categorizar y marcar favoritos | P1 | MVP-04 | Filtros se aplican en backend y respetan permisos | 20–32 h | Pendiente | Sin búsqueda |
| MVP-07 | Como usuario, puedo subir un documento original privado | P1 | MVP-02, ADR-010 | Validación de tipo/tamaño, almacenamiento privado y vínculo de receta | 32–48 h | Pendiente | Sin Documents |
| MVP-08 | Como usuario, puedo importar texto o PDF y revisar la extracción | P1 | MVP-07, Fase 04 | El original no cambia; resultado requiere aceptación humana | 32–56 h | Pendiente | OCR no validado |
| MVP-09 | Como operador, puedo respaldar y restaurar el entorno de desarrollo | P0 | F01B-04, F02-03 | Backup consistente y restauración probada en estado aislado | 16–28 h | Pendiente | Sin base propia |
| MVP-10 | Como equipo, puedo verificar el MVP en CI | P0 | F02-04, MVP-01–09 | Builds, pruebas y checks de seguridad pasan desde checkout limpio | 20–32 h | Pendiente | Sin CI |

## Evolución a versión 1.0 y posterior

| ID | Historia / tarea | Prioridad | Dependencias | Criterios de aceptación | Estimación | Estado | Evidencia |
|---|---|---|---|---|---:|---|---|
| V1-01 | Compartir y comentar recetas; conservar autoría e historial | P1 | MVP-02/03/05 | Permisos, auditoría y revisión de cambios verificables | 40–70 h | Pendiente | Sin Sharing/Audit |
| V1-02 | Exportar libro de recetas PDF | P2 | MVP-05, V1-01 | Exportación respeta permisos y mantiene atribución/originales | 32–56 h | Pendiente | Sin exportación |
| V1-03 | Integrar proveedor cloud de archivos priorizado | P2 | F01B-01, MVP-07 | OAuth scopes mínimos, revocación y pruebas de importación | 40–80 h por proveedor | Pendiente | Proveedores no elegidos |
| V1-04 | Añadir i18n ES/EN/FR y responsive/PWA | P1 | F02-01, MVP-04 | Flujos principales accesibles en tres idiomas y tamaños acordados | 40–72 h | Pendiente | Sin frontend |
| V1-05 | Evaluar nutrición, alergias y revisión de estimaciones | P2 | MVP-04, ADR-009 | Datos identificados como estimados; alérgenos sujetos a revisión | 32–56 h | Pendiente | Reglas pendientes |
| FUT-01 | Planes de menú y listas de compra | P2 | MVP-04/06 | Raciones/unidades consistentes y lista editable | 60–100 h | Pendiente | No implementado |
| FUT-02 | Asistente IA, sustituciones, traducción y búsqueda semántica | P2 | ADR-009, privacidad y evaluación | Costes, proveedores, evaluación y revisión humana documentados | 80–160 h | Pendiente | RAG no justificado todavía |
| FUT-03 | OCR manuscrito y extracción multimodal | P2 | MVP-07/08 | Benchmarks por idioma/calidad y revisión humana | 80–180 h | Pendiente | Herramientas locales no prueban calidad |

## Estimaciones agregadas

- **MVP desde una fundación técnica lista:** aproximadamente **244–392 horas** para identidad, Workspaces, recetas, documentos/importación inicial, backup/restore y CI.
- **MVP desde el baseline anterior a Fase 01A:** aproximadamente **370–628 horas**, sumando Fase 01A documental (30–49 h), Fase 01B (22–44 h), Fase 01C sandbox (40–80 h), Fase 02 scaffold (34–63 h) y MVP (244–392 h). Desde el estado actual, queda aproximadamente **336–571 horas** hasta MVP.
- **Versión 1.0:** aproximadamente **554–962 horas** desde el baseline anterior a Fase 01A; desde el estado actual, **520–905 horas**. Incluye compartir/comentar, PDF, un conector cloud, i18n/PWA y nutrición. Cada conector adicional agrega 40–80 h.
- **Visión completa:** aproximadamente **774–1,402 horas** desde el baseline anterior a Fase 01A; desde el estado actual, **740–1,345 horas**, incluyendo planificación, compras, IA avanzada y OCR manuscrito. Cada conector adicional aumenta el total.

Son estimaciones de planificación, no compromisos ni calendario. No incluyen espera por terceros, operación continua, contratación, despliegue productivo completo ni la incertidumbre adicional de OCR manuscrito. Añadir al menos 30% de contingencia hasta validar proveedores, calidad OCR y UX; recalibrar después de las primeras historias.

La comparación por modalidad (tradicional, asistida por agentes y Agent First formativo), con horas de revisión/QA y conversión a dedicaciones de 2/4/8 h por día, está en [docs/effort-estimates.md](docs/effort-estimates.md). No se aplica un factor porcentual automático por usar IA.
