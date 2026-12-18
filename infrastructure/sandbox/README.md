# Sandbox local de desarrollo

Este directorio contiene la imagen, configuración Compose, comandos y pruebas de un workspace aislado. No crea una aplicación del producto ni modifica configuraciones globales del host.

## Construcción y uso

Desde la raíz del repositorio:

```bash
infrastructure/sandbox/scripts/sandboxctl config dev-workspace
infrastructure/sandbox/scripts/sandboxctl build dev-workspace
infrastructure/sandbox/scripts/sandboxctl up dev-workspace
infrastructure/sandbox/scripts/sandboxctl status dev-workspace
infrastructure/sandbox/scripts/sandboxctl exec dev-workspace -- opencode --version
infrastructure/sandbox/scripts/sandboxctl exec dev-workspace -- dotnet --info
infrastructure/sandbox/scripts/sandboxctl logs dev-workspace
infrastructure/sandbox/scripts/sandboxctl sync-status dev-workspace
infrastructure/sandbox/scripts/sandboxctl sync-in dev-workspace feature/my-change
infrastructure/sandbox/scripts/sandboxctl export-patch dev-workspace > /tmp/dev-workspace.patch
infrastructure/sandbox/scripts/sandboxctl stop dev-workspace
infrastructure/sandbox/scripts/sandboxctl start dev-workspace
```

`up` crea el contenedor si no existe y copia una instantánea del `HEAD` actual (no del árbol de trabajo sin commit) a un volumen nombrado, mediante un Git bundle temporal transmitido por stdin. El seed se valida en staging y solo se activa después de comprobar origen, branch, commit y estado limpio. `recover-seed` conserva el staging previo y promueve solo una copia completa que vuelve a validar; si no existe, crea una nueva copia verificada en otro staging.

No se monta el checkout anfitrión ni se necesitan credenciales GitHub; el remoto público HTTPS es solo metadato: el sandbox no tiene red y no puede hacer fetch, push ni restaurar paquetes. `sync-in` transmite un commit/ref local permitido y solo hace fast-forward con el checkout del sandbox limpio. `export-patch` entrega un diff para revisión; no lo aplica ni ejecuta contenido en el host. Revise el archivo antes de considerar cualquier aplicación. Los cambios sin commit del host no se incluyen en `up` ni en `sync-in`.

`exec` inicia el programa como usuario `agent` dentro del contenedor. Puede ejecutarse `opencode`, pero no se deben proporcionar credenciales personales hasta que exista una política de secretos y egress aprobada.

## Qué hace cada archivo

- `Dockerfile`: combina las imágenes oficiales de Node 26 y .NET SDK 10 fijadas por digest; instala herramientas Linux solo dentro de la imagen; instala OpenCode 2.6.3 permitiendo su postinstall oficial; crea el usuario UID/GID 10001, prepara rutas escribibles y termina con `USER 10001:10001`.
- `compose.yaml`: aplica identidad, filesystem de solo lectura, red `none`, capacidades, `no-new-privileges`, límites, healthcheck, logs rotados y volúmenes etiquetados. El nombre del proyecto lo entrega `sandboxctl`; no declara `container_name` ni puertos.
- `.dockerignore`: excluye `.git`, `.env*`, claves, certificados privados, `known_hosts`, tests, scripts y documentación del contexto de construcción.
- `scripts/sandboxctl`: valida/normaliza el ID, selecciona el proyecto Compose, construye, inicia, copia commits con staging, valida el checkout, sincroniza fast-forward y exporta parches para revisión. `down` nunca borra volúmenes.
- `tests/test-sandboxctl.sh`: prueba IDs y configuración Compose sin crear contenedores.
- `tests/validate-runtime.sh`: comprueba límites efectivos, identidad, permisos, labels, mounts, versiones, red, salud, checkout y OpenCode.
- `tests/test-entrypoint.sh`: comprueba validación de identidad y selección del layout nuevo o legacy.
- `tests/test-opencode-integrity.sh`: prueba el verificador SRI con entrada válida e inválida.
- `tests/test-seed-recovery.sh`: usa un ID de workspace nuevo para comprobar recuperación sin borrar staging parcial.
- `tests/test-synchronization.sh`: usa un segundo ID de workspace nuevo para probar volúmenes aislados y export en scratch.
- `tests/test-lifecycle.sh`: prueba el SHA-256 de un archivo temporal a través de `down` y recreación; rechaza un marcador previo, limpia solo su propio archivo y conserva volúmenes.

## Versiones fijadas

- Node `26.15.1` — `node:26.15.1-bookworm-slim@sha256:f0998f07e1c8e9b5a537a36d4ca451c4a396716763543034a03d417f437af702`.
- .NET SDK `10.0` — `mcr.microsoft.com/dotnet/sdk:10.0@sha256:1c547a334138af68cb39bc40ac7cb312d805818994691ac7bd4548340947a0fa`.
- OpenCode CLI `@opencode/cli@2.6.3`; el hash SRI SHA-512 del tarball está fijado y se comprueba antes de instalarlo.
- Paquetes adicionales de Ubuntu Noble se toman del repositorio oficial vigente al construir. No se fija un snapshot apt; una reconstrucción futura puede recoger revisiones de seguridad más recientes.

La compatibilidad oficial confirmada es [Angular 22 con Node 26 y TypeScript 6.0](https://angular.dev/reference/versions), y [EF Core 10 con .NET 10](https://learn.microsoft.com/en-us/ef/core/what-is-new/ef-core-10.0/whatsnew). La selección de Node 26 LTS se puede contrastar en [Node.js Releases](https://nodejs.org/en/about/previous-releases); la versión .NET en [What's new in .NET 10](https://learn.microsoft.com/en-us/dotnet/core/whats-new/dotnet-10/overview). Angular/EF CLI y bibliotecas de UI se instalarán localmente en proyectos futuros, no como herramientas globales del host.

OpenCode se instala siguiendo su [documentación oficial](https://opencode.ai/docs/). Su CLI se comprobó sin login ni llamada a proveedor.

## Diferencia entre recursos Docker

- **Imagen**: plantilla inmutable con SDKs y herramientas; el tag actual es `sandbox-recetas-dev:2.6.3`.
- **Contenedor**: proceso de workspace reemplazable; el nombre deriva del proyecto Compose y el ID validado.
- **Volumen**: datos persistentes de código, caches, `DOTNET_CLI_HOME` y estado/configuración OpenCode. Son seis volúmenes por proyecto, etiquetados; detener/recrear el contenedor no los borra.
- **Red**: no se crea una red Compose para el servicio. `network_mode: none` deja solo la interfaz de loopback del contenedor: no hay salida ni acceso al host.

Ver pruebas y procedimiento de retirada en [docs/sandbox-operations.md](../../docs/sandbox-operations.md).
