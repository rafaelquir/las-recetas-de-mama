# ADR 011: Estrategia de sandbox Docker

- Estado: Dirección aprobada por el propietario; implementación F01C.2 y validación efectiva en curso.
- Fecha: 2026-12-17.

## Contexto

Se busca workspace reproducible por proyecto/worktree y agentes, sin exponer otros repositorios ni secretos.

## Dirección aprobada

Utilizar una receta Orca por workspace y Docker Compose como mecanismo de aprovisionamiento local en la VPS existente, sin proveedor de VM externo. La receta se usa solo si la integración satisface los límites de seguridad y el contrato instalado de Orca.

El agente debe ejecutarse como usuario Linux sin privilegios administrativos, con límites de recursos, filesystem y persistencia explícitos, red restringida y sin acceso a Docker socket, HOME anfitrión, claves SSH privadas, secretos ni otros proyectos. El provisionador conserva los permisos de crear/retirar el runtime; no se entregan al agente.

## Implementación F01C.2

Se construyó `infrastructure/sandbox/` como modalidad Compose autónoma, offline y sin SSH: usuario UID/GID 10001, rootfs read-only, capabilities retiradas, `no-new-privileges`, límites Docker, seis volúmenes etiquetados, logs rotados y sin puertos/red de ejecución. La imagen verifica SRI SHA-512 del tarball OpenCode. El seeding valida el checkout antes de activarlo; recovery preserva el estado parcial. Se probaron herramienta, identidad, límites, mounts, ausencia de credenciales, persistencia al recrear y aislamiento de dos workspaces. `sandboxctl` permite `sync-in` fast-forward de commits locales y exporta patches para inspección, sin aplicar contenido en el host.

La receta nativa Orca no se implementó. El contrato SSH local requiere puerto publicado y confianza de host; `network_mode: none` no permite publicarlo y la documentación no ofrece trust-store SSH por workspace. Cambiar a una bridge no demuestra aislamiento de servicios del host; endurecerla requiere cambios globales de red fuera del alcance. La receta en rama feature tampoco sería visible en el picker mientras no esté en el checkout primario. El doctor no se ejecutó porque no hay una receta válida en `orca.yaml`.

## Validación pendiente

Integración nativa Orca y ciclo sleep/wake, backup/restore de volúmenes, operación después de reiniciar el host y gateway egress/MCP. `sync-in` pasó mismo-commit y fast-forward real en un workspace secundario contra un commit de prueba en clon scratch; divergencia se rechazó en la prueba aislada. SQL y MCP global permanecen fuera del alcance. El contenedor comparte kernel con el host y el modo sin red no puede restaurar paquetes externos.
