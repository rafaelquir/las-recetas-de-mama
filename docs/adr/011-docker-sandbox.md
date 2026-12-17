# ADR 011: Estrategia de sandbox Docker

- Estado: Propuesta sujeta a validación del entorno de desarrollo.
- Fecha: 2026-12-17.

## Contexto

Se busca workspace reproducible por proyecto/worktree y agentes, sin exponer otros repositorios ni secretos.

## Propuesta

Contenedor Linux no root, límites de recursos, red controlada, mounts explícitos y persistencia por proyecto. No `--privileged`, Docker socket, HOME completo, llaves SSH privadas ni acceso implícito a otros datos. Separar permisos de provisionador y agente.

## Validación pendiente

Modo de conexión Orca, aislamiento efectivo, disponibilidad de 2 CPU/4 GB, política de egress, SQL aislado, persistencia, backups y compatibilidad MCP. No crear/provisionar sandbox por este ADR.
