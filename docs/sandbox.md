# Sandbox de desarrollo

## Estado de Fase 01C.2.1

Se implementó una primera modalidad Docker Compose independiente para desarrollo sin conexión. La imagen y el contenedor se probaron en la VPS autorizada. El agente no requiere ni recibe credenciales durante esta fase.

La consolidación añade identidad de workspace obligatoria, validación de integridad SRI SHA-512 del tarball OpenCode, seeding en staging con recuperación no destructiva, verificación del checkout y comandos de sincronización offline. Build, runtime y pruebas de recuperación, persistencia y dos workspaces independientes ya se ejecutaron. `sync-in` se validó contra el mismo commit y mediante fast-forward real a un commit de prueba creado solo en un clon scratch; también se comprobó el rechazo de divergencia. El checkout principal del anfitrión no cambió y sus modificaciones sin commit no se transfieren.

La receta nativa de Orca **no quedó integrada**. El contrato SSH documentado requiere publicar un puerto para que Orca alcance el contenedor y confiar la clave del servidor en el almacén `known_hosts` del host; el contrato no ofrece un archivo de confianza por workspace. Publicar SSH requiere conectar el contenedor a una red y no permite demostrar el bloqueo hacia interfaces/servicios del host sin reglas de firewall, que están fuera del alcance autorizado. Esta versión evita esa superficie usando `network_mode: none`. Además, Orca solo muestra recetas declaradas en el checkout primario, no una receta presente únicamente en una rama de feature. No se creó `orca.yaml` ni se ejecutó el doctor sin una receta segura y válida.

La limitación no impide usar Compose directamente. Los detalles operativos están en [sandbox-operations.md](sandbox-operations.md), y los archivos ejecutables están en [`infrastructure/sandbox/`](../infrastructure/sandbox/README.md).

## Límites efectivos

- Un contenedor Compose por identificador de workspace validado; el nombre del proyecto se normaliza y añade un sufijo hash estable. No se fija `container_name`.
- El proceso de desarrollo usa UID/GID `10001`, sin `sudo`, con todas las capacidades retiradas y `no-new-privileges`.
- El root filesystem es de solo lectura; código y estado permitido viven en volúmenes con etiquetas del proyecto.
- No se montan el checkout del host, HOME, socket Docker, claves SSH, otros repositorios, bases de datos ni estado global de Engram.
- El servicio tiene `network_mode: none`, no expone puertos y no dispone de rutas de red para acceder al host o Internet. No se creó una red Compose para el agente.
- Límites efectivos: 2 CPU, memoria 2 GiB, memoria+swap 2 GiB, 512 PIDs e init habilitado. Los logs JSON rotan a 10 MiB con tres archivos.
- Los volúmenes de código y caches sobreviven a `stop`, `start` y a la recreación del contenedor. `down` elimina el contenedor, pero conserva los volúmenes.

Docker comparte el kernel Linux del host: este sandbox reduce exposición y recursos, pero no equivale a una VM ni a una frontera contra vulnerabilidades del kernel.

## Herramientas y compatibilidad

Dentro de la imagen están Node.js 26.15.1/npm 11.21.3, .NET SDK 10.0.405 y runtimes ASP.NET Core/.NET 10.0.16, Git 2.43.0, Python 3.12.3, curl 8.5.0, certificados CA y OpenCode 2.6.3. La imagen usa las bases oficiales Node y Microsoft .NET fijadas por digest.

La tabla oficial de [Angular 22](https://angular.dev/reference/versions) admite Node 26 y TypeScript 6.0 (`>=6.0 <6.1`). La documentación de [EF Core 10](https://learn.microsoft.com/en-us/ef/core/what-is-new/ef-core-10.0/whatsnew) requiere .NET 10. Esa compatibilidad se verifica por matriz oficial; Angular, TypeScript, Angular CLI, Material, Tailwind y EF CLI no se instalan globalmente en la imagen. Se añadirán como dependencias locales cuando se autorice el scaffolding.

OpenCode está instalado y `opencode --version` se ejecutó correctamente. No está autenticado y no se probó proveedor, modelo, MCP ni API. La red sin conexión impide restaurar paquetes externos en tiempo de ejecución; habilitar un gateway de salida requiere una decisión y validación de seguridad futura.

## Engram y SQL

No se monta ni se conecta el almacenamiento global de Engram. La partición por nombre de proyecto no es un límite de seguridad; una integración futura requiere un gateway autenticado y limitado al proyecto.

No se conectó SQL Server, no se creó base/login ni se ejecutó migración. El sandbox no tiene acceso de red a SQL.

## Pendiente

- Integración Orca por workspace compatible con estas restricciones de red y confianza de SSH, sin publicar la receta de una rama como integración efectiva.
- Probar recuperación del host después de reinicio y backup/restauración de los volúmenes.
- Decidir egress controlado para restore de npm/NuGet/Python y cualquier conexión futura aprobada.
- Elegir método de secretos y gateway MCP; no se seleccionan aquí.
