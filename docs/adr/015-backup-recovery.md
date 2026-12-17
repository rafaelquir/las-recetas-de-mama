# ADR 015: Estrategia de backup y recuperación

- Estado: Requisito aceptado; procedimiento concreto pendiente.
- Fecha: 2026-12-17.

## Contexto

Recetas, originales, historial, permisos e identidades no se reconstruyen solo desde código.

## Decisión de requisito

Diseñar backup consistente y restauración probada por entorno; definir retención, cifrado, RPO/RTO y responsable antes de producción. El desarrollo no usa datos reales de producción ni respaldos de otros sistemas.

## Consecuencias y pendientes

SQL Server requiere respaldo/restauración de DB y documentos coordinados; pruebas deben comprobar vínculos y permisos restaurados. Elegir frecuencia, retención, copias externas, cifrado y simulacro. No reutilizar ni alterar las copias de otros sistemas.
