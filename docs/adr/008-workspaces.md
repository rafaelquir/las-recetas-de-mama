# ADR 008: Aislamiento mediante Workspaces

- Estado: Aceptada como requisito; modelo de membresía pendiente.
- Fecha: 2026-12-17.

## Contexto

El producto necesita recetarios personales, familiares y compartidos por varios usuarios.

## Decisión

Cada recurso pertenece a un Workspace. Cada operación valida en backend la membresía, rol, acción y pertenencia del recurso. Los espacios personales y familiares son ámbitos diferenciados.

## Consecuencias y pendientes

Facilita consultas y auditoría por ámbito, pero un filtro de UI o un ID de Workspace no es autorización. Definir roles, invitados, salida, transferencia, borrado, sharing externo y pruebas negativas entre dos Workspaces.
