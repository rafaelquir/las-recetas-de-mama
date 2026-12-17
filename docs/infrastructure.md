# Infraestructura

## Entornos

- Desarrollo en un entorno privado administrado por el propietario; los identificadores y la topología del host no se publican.
- Producción futura en VPS, pendiente de diseño y validación.
- Desarrollo, pruebas y producción deben separar datos, secretos, identities, servicios y backups.
- Docker Compose es la dirección para desarrollo local; ningún contenedor del producto existe aún.

## Estado de implementación

No se publica un inventario del host privado. La capacidad, servicios y límites se deben verificar de nuevo antes de diseñar o provisionar el entorno. No se asume que un SQL Server existente pertenezca a este producto; se requiere una instancia/base y credenciales aisladas, autorizadas para recetas.

## Diseño futuro

Compose separado por entorno con servicios del proyecto, SQL de desarrollo propio, volúmenes con propietario/permisos definidos, healthchecks y secretos inyectados externamente. No publicar puertos de depuración ni bases de datos a interfaces públicas. CI debe poder validar la configuración sin desplegar.

## Operación

Documentar startup/shutdown, logs, métricas, rotación, migraciones, backup/restore, actualización y rollback antes de producción. La configuración operativa del host queda fuera del repositorio público.
