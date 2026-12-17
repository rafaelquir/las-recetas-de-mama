# ADR 001: Monorepo

- Estado: Aceptada como estructura objetivo por el propietario.
- Fecha: 2026-12-17.

## Contexto

Frontend Angular, API .NET, servicios auxiliares, SQL, infraestructura, pruebas y docs evolucionan juntos; el checkout actual aún no contiene esos componentes.

## Decisión

Usar un repositorio monorepo con límites visibles `frontend/`, `backend/`, `services/`, `infrastructure/`, `database/`, `tests/`, `scripts/` y `docs/`.

## Consecuencias y pendientes

Facilita cambios verticales y CI conjunta, pero requiere ownership de carpetas, builds selectivos y reglas para secretos/artefactos. No implica microservicios ni sincronización automática. El remoto y la rama principal no están configurados.
