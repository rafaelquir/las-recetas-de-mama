# Infraestructura

## Entornos

- Desarrollo se ejecuta en un contenedor Compose aislado por workspace.
- El agente no recibe acceso al daemon Docker, al HOME del host, a claves ni a otros repositorios.
- Producción futura, SQL, backups y servicios de aplicación no forman parte del sandbox de esta fase.
- No se utiliza proveedor externo ni se reserva capacidad del host para otros proyectos.

## Estado de Fase 01C.2.1

Existe una imagen local `sandbox-recetas-dev:2.6.3` con verificación SRI SHA-512 del tarball OpenCode y un entorno Compose por workspace. Compose limita CPU/RAM/PIDs, usa rootfs read-only, volúmenes dedicados, logs rotados y `network_mode: none`. El seed inicial se valida en staging; la recuperación preserva estados parciales. `sandboxctl` comprueba el repositorio y ofrece sincronización fast-forward desde un ref/commit local y exportación de patches para inspección, sin aplicar ni ejecutar contenido en el host. Las pruebas runtime, recovery, persistencia y aislamiento entre dos workspaces pasaron. `sync-in` pasó mismo-commit y fast-forward a un commit de prueba en un clon scratch, sin alterar el checkout principal. No se publica puerto ni se crea una red Compose de servicio. La guía de operación está en [docs/sandbox-operations.md](sandbox-operations.md).

Orca no dispone de una receta segura validada para esta configuración: SSH requiere un puerto y confianza del host; la alternativa offline deliberadamente no tiene interfaz de red. No se añadió `orca.yaml`; la operación actual es mediante `sandboxctl`. La imagen/Compose no cambia configuraciones del host.

## Persistencia y recursos

Compose crea seis volúmenes con etiquetas de sandbox y workspace: código, npm cache, NuGet cache, `DOTNET_CLI_HOME`, configuración OpenCode y estado OpenCode. Las pruebas confirmaron separación de volúmenes entre dos IDs; `stop`, `start` y `down` conservan dichos volúmenes. No hay backup/restauración implementados; definirlos y probarlos es trabajo pendiente.

La construcción usa imágenes base oficiales fijadas por digest y versiones exactas de Node/OpenCode. Los paquetes Ubuntu se instalan desde repositorios oficiales vigentes; para reproducibilidad binaria completa se necesitaría fijar también el snapshot de paquetes.

## Seguridad, SQL y Engram

El runtime no tiene red: no puede acceder a servicios del host, Engram, SQL, GitHub o proveedores IA. No se crearon bases ni usuarios SQL ni se conectó con bases de datos. El entorno no comparte datos, volúmenes, secretos ni contenedores de otros proyectos.

No se integró el almacén global de Engram. Una futura integración requerirá un gateway de alcance por proyecto y autenticación aprobada. La configuración de secretos continúa pendiente de ADR-013.

## Limitaciones y operación futura

- Para restores de npm/NuGet/Python, SQL dev o MCP, diseñar primero una política de egress/gateway con pruebas de denegación. No cambiar firewall para habilitarlo.
- La receta Orca requiere resolver una ruta SSH/host-trust compatible con no tener red durante ejecución, o una capacidad nativa equivalente; el flujo de `sandboxctl` no se presenta como integración Orca.
- Docker comparte kernel con el host y no equivale a una VM contra un escape de kernel.
- Ningún servicio de producción, backup o configuración global del host está administrado por estos archivos.
