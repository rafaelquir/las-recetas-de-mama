# ADR 006: Entity Framework Core y SQL Server

- Estado: Aceptada como stack objetivo; versión e instancia pendientes.
- Fecha: 2026-12-17.

## Contexto

Se requiere persistencia relacional, migraciones revisables, relaciones e integridad transaccional.

## Decisión

Usar EF Core con SQL Server, repositorios/consultas delimitados por módulos y migraciones controladas.

## Consecuencias y pendientes

La CLI EF global 8.0.10 no representa la versión objetivo 10. La instancia SQL existente está identificada con otro proyecto; no reutilizarla sin base separada, credenciales mínimas, aislamiento y autorización. Definir concurrencia, backups y policy de migración antes de persistir datos reales.
