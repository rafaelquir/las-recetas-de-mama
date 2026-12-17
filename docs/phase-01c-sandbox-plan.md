# Fase 01C — Sandbox y entorno de desarrollo

## Objetivo y límites

Preparar un entorno reproducible y aislado por proyecto/Workspace o worktree antes de implementar aplicaciones. Esta fase comienza con diseño y comprobaciones de lectura; provisionar recursos requiere autorización explícita y coordinación operativa.

## Tareas

| ID | Trabajo | Prioridad | Dependencias | Criterios de aceptación | Estimación | Estado | Evidencia |
|---|---|---|---|---|---:|---|---|
| SBX-01 | Verificar recursos y modo de conexión disponible | P0 | Aprobación de lectura | CPU/RAM/disco/cuotas y modo Orca documentados sin acceder a otros proyectos | 4–8 h | Pendiente | Lectura, sin provisionamiento |
| SBX-02 | Modelar amenazas y límites | P0 | SBX-01 | Actor, host, contenedor, filesystem, red, SQL y secretos delimitados | 4–8 h | Pendiente | Revisar ADR-011 |
| SBX-03 | Diseñar unidad por Workspace/worktree y lifecycle | P0 | SBX-02 | Crear/suspender/reanudar/recrear/retirar con ownership y fallos parciales descritos | 8–16 h | Pendiente | No existen scripts de ciclo de vida |
| SBX-04 | Definir persistencia y cachés | P0 | SBX-03 | Código persiste; cachés separadas y limpiables; restore probado | 6–12 h | Pendiente | No crear volúmenes durante diseño |
| SBX-05 | Definir agentes y puente MCP | P1 | SBX-02/04 | OpenCode primero; Codex/Claude evaluados; memoria global no montada | 6–12 h | Pendiente | Acceso limitado por proyecto verificable |
| SBX-06 | Probar seguridad y resource limits | P0 | SBX-03–05 | Non-root, sin Docker socket, aislamiento entre workspaces, límites y puertos verificados | 8–16 h | Pendiente | Datos sintéticos únicamente |
| SBX-07 | Documentar operación, backup y reversión | P1 | SBX-03–06 | Setup reproducible, backup consistente y retiro sin pérdida de código | 4–8 h | Pendiente | Revisar ADR-015 |

## Invariantes de seguridad

- Nunca `--privileged`, Docker socket, HOME completo, claves privadas ni mounts de otros repositorios.
- El agente no obtiene permisos para crear o destruir el runtime anfitrión.
- Red sin exposición pública por defecto y egress explícito.
- SQL futuro exclusivo del producto y con mínimo privilegio; no reutilizar datos de otro servicio.
- La separación lógica por nombre de proyecto de Engram no es una frontera de seguridad. Usar gateway con allowlist o store separado, no montar el store global.
- No copiar secretos a imágenes, logs, Compose versionado o historial Git.

## Decisiones necesarias

Modo de conexión Orca, límites de recursos, almacenamiento persistente, conectividad a SQL, método de autorización del MCP, costes y tolerancia a pérdida. El sandbox no se crea hasta cerrar las decisiones y obtener autorización operativa.
