# Operación del sandbox

## Requisitos y límites

Se requiere Docker Engine y Compose v2 en un host Linux. La versión probada fue Docker 29.1.3 y Compose 2.40.3; no se modificaron sus instalaciones.

El sandbox es offline en ejecución. La construcción de imagen descarga bases y paquetes de sus orígenes oficiales. No ejecutar el build si el espacio disponible puede comprometer servicios existentes; comparar `df -h /` y `docker system df` antes/después. No usar `docker system prune`, `docker volume prune` ni `docker compose down -v`.

## Operación diaria

Usar un ID opaco, no un nombre de persona ni secreto. Solo admite letras, números, punto, guion y guion bajo, comienza por letra/número y tiene como máximo 64 caracteres. El script normaliza a minúsculas/guiones y añade un sufijo derivado del ID para evitar colisiones comunes.

```bash
infrastructure/sandbox/scripts/sandboxctl project-name dev-workspace
infrastructure/sandbox/scripts/sandboxctl config dev-workspace
infrastructure/sandbox/scripts/sandboxctl build dev-workspace
infrastructure/sandbox/scripts/sandboxctl up dev-workspace
infrastructure/sandbox/scripts/sandboxctl status dev-workspace
infrastructure/sandbox/scripts/sandboxctl exec dev-workspace -- opencode /workspace
infrastructure/sandbox/scripts/sandboxctl exec dev-workspace -- dotnet --info
infrastructure/sandbox/scripts/sandboxctl logs dev-workspace
infrastructure/sandbox/scripts/sandboxctl sync-status dev-workspace
infrastructure/sandbox/scripts/sandboxctl sync-in dev-workspace feature/my-change
infrastructure/sandbox/scripts/sandboxctl export-patch dev-workspace > /tmp/dev-workspace.patch
infrastructure/sandbox/scripts/sandboxctl stop dev-workspace
infrastructure/sandbox/scripts/sandboxctl start dev-workspace
infrastructure/sandbox/scripts/sandboxctl down dev-workspace
```

`up` crea volúmenes solo para el proyecto seleccionado y copia el `HEAD` de la rama activa a `code`; los cambios sin commit del host no se incluyen. La copia se produce desde un bundle local temporal, no mediante un bind mount del repositorio. El checkout se crea en staging dentro del volumen y se activa mediante rename solo tras verificar remoto, rama, commit y estado limpio. `stop`/`start` conservan el contenedor y sus volúmenes. `down` retira el contenedor del proyecto, pero conserva todos los volúmenes. `up` vuelve a usar la copia existente; si el checkout es inválido o el volumen contiene estado desconocido, se detiene sin sobrescribirlo.

Si una interrupción dejó un staging identificado, `sandboxctl recover-seed <id>` puede promover un seed completo que vuelva a validar o crear un seed nuevo en otro staging; nunca borra el contenido parcial. `sync-status` muestra los commits y el estado limpio/sucio de ambos lados. `sync-in <id> <branch-o-commit-local>` envía únicamente un ref/commit que exista en el repositorio local autorizado y exige que el checkout del sandbox esté limpio; solo acepta avance fast-forward. No ejecuta hooks durante el fetch/merge. `export-patch <id>` imprime un diff, incluyendo cambios no rastreados permitidos, para revisión manual. No lo aplica en el host ni ejecuta código exportado. Revise rutas/contenido antes de cualquier aplicación posterior.

OpenCode instalado y ejecutable no significa autenticado ni operativo con proveedor. Esta fase probó `opencode --version` solamente; no introdujo credenciales ni llamó APIs. Como no hay red durante ejecución, la UI puede iniciarse localmente, pero no completar llamadas a modelos externos ni descargar dependencias.

## Validación reproducible

```bash
infrastructure/sandbox/tests/test-sandboxctl.sh
infrastructure/sandbox/tests/test-entrypoint.sh
infrastructure/sandbox/tests/test-opencode-integrity.sh
infrastructure/sandbox/tests/test-seed-recovery.sh <workspace-id-nuevo>
infrastructure/sandbox/tests/test-synchronization.sh <workspace-existente> <workspace-id-nuevo>
infrastructure/sandbox/tests/validate-runtime.sh dev-workspace
infrastructure/sandbox/tests/test-lifecycle.sh dev-workspace
```

El test de lifecycle detiene/elimina y recrea únicamente el contenedor del workspace indicado, compara SHA-256 de un marcador reservado (rechaza si ya existía) en el volumen de código y limpia solo su propio contenido. Deja el contenedor en ejecución y conserva volúmenes. `test-seed-recovery` y `test-synchronization` requieren IDs nuevos: comprueban que no existan recursos previos para esos IDs y conservan sus volúmenes al terminar.

La inspección de recursos se limita al contenedor/volúmenes cuyo `com.docker.compose.project` coincide con el ID normalizado. El healthcheck de Compose verifica que Node ejecuta; no prueba un servicio web, IA, SQL ni MCP.

## Orca y SSH

La CLI instalada ofrece `orca vm recipe doctor` y la skill describe recetas SSH por workspace. El contrato SSH requiere un puerto alcanzable, una clave cliente y la clave del servidor confiada por el host. El modo más restrictivo de esta implementación (`network_mode: none`) no puede publicar ese puerto; una bridge interna no prueba por sí sola el bloqueo hacia interfaces del host y endurecerla puede requerir firewall, que no está autorizado. El esquema documentado tampoco ofrece una ruta `known_hosts` específica por workspace. Por ello no se creó una receta ficticia ni se ejecutó el doctor sin `orca.yaml` válido. No modificar la configuración global de Orca para sortearlo.

Además, el selector Orca solo muestra recetas declaradas en el checkout primario; una receta agregada únicamente a una rama feature requiere posteriormente una entrega autorizada a la rama primaria antes de aparecer en el picker. No se hicieron commits durante esta fase.

## Retirada controlada

1. `sandboxctl stop <id>` conserva contenedor y datos; `sandboxctl down <id>` elimina el contenedor del proyecto y conserva volúmenes.
2. Antes de retirar datos, hacer backup y probar restauración según la política que se apruebe. Actualmente no hay backup automático.
3. Si el propietario autoriza borrar datos, obtener el nombre con `sandboxctl project-name <id>`, listar volúmenes filtrando por `com.docker.compose.project=<nombre>` y comprobar individualmente sus etiquetas de workspace.
4. Eliminar únicamente los volúmenes exactos de ese proyecto tras confirmar que el backup es recuperable. Esta versión no ofrece borrado automático de volúmenes.

No usar `docker volume prune`, `docker system prune`, `docker compose down -v`, ni eliminar redes/imágenes de otros proyectos. La imagen `sandbox-recetas-dev:2.6.3` se comparte entre workspaces de esta solución y se conserva al retirar un workspace.

## Problemas comunes

- **No puede instalar paquetes dentro del sandbox:** comportamiento esperado; runtime sin red. No cambiar Compose a bridge/host ni tocar firewall sin decisión y pruebas de egress.
- **`sandboxctl up` encuentra un volumen no vacío sin Git:** no sobrescribe datos; inspeccionar y respaldar el volumen antes de decidir.
- **OpenCode muestra error de autenticación/proveedor:** no se proporcionaron credenciales; no significa que el CLI no esté instalado.
- **Espacio de disco bajo:** no borrar cachés o recursos globales automáticamente; revisar el proyecto exacto, su retención y los servicios anfitriones antes de proponer una limpieza.
