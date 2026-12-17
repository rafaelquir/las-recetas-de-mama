# Estrategia de pruebas

## Pirámide propuesta

- Unitarias del dominio: reglas, cantidades/unidades, permisos puros y validación.
- Aplicación: casos de uso con puertos falsos/fixtures sintéticos.
- Integración: API, EF Core y SQL Server de pruebas aislado; verificar datos y efectos, no solo status HTTP.
- Contrato: OpenAPI, adapters OIDC/AI/import y compatibilidad por proveedor.
- Frontend: unitarias de componentes/servicios y E2E del flujo accesible.
- Seguridad: aislamiento entre dos Workspaces, denegación por defecto, CSRF/SSRF/upload limits y redacción de logs.
- Recuperación: backup y restore a entorno desechable, comprobando conteos y acceso.

## Test-first

Para cada regla determinista nueva, escribir primero una prueba pública que falle, implementar, hacerla pasar y refactorizar. Las pruebas deben comprobar todos los efectos observables, incluyendo persistencia, errores y permisos. Fixtures con datos sintéticos; nunca recetas privadas ni credenciales reales.

## CI y datos de prueba

CI debe restaurar/build/test sin acceder a producción ni servicios personales. La base de pruebas se crea y destruye mediante configuración propia; no comparte volúmenes, secretos ni directorios con desarrollo. La elección exacta de xUnit/Angular runner/E2E está pendiente de scaffolding y ADR.

## Criterios de aceptación

Pruebas reproducibles desde checkout limpio; fallos con diagnóstico; coverage como señal, no sustituto de pruebas de comportamiento; integración de autorización negativa; y test de migración sobre copia aislada cuando haya esquema.
