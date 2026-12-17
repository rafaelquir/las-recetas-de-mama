# Sandbox de desarrollo

## Estado

El sandbox Docker/Orca es una dirección de evaluación, no una instalación del proyecto. Ningún límite de CPU/RAM o topología queda reservado por este documento.

## Requisitos de diseño

- Instancia aislada por proyecto/Workspace o proceso de agente; persistir solo código y cachés aprobadas.
- Usuario no root, sin privilegios adicionales, sin Docker socket, sin HOME completo, sin claves privadas SSH y sin otros repositorios.
- CPU, memoria, procesos, espacio y duración limitados.
- Red aislada, puertos no públicos por defecto y egress definido; SQL de desarrollo accesible solo al servicio/proyecto autorizado.
- Secretos efímeros y de alcance mínimo; no integrarlos en imagen, logs, Compose versionado ni memoria del agente.
- Separar permisos para crear/destruir sandbox de los permisos del agente dentro de él.
- Dejar explícita la persistencia a través de recreación y un procedimiento de borrado sin perder backups.

## Engram y agentes

No montar el almacén global de memoria del host directamente en un contenedor. La partición por nombre de proyecto de Engram no es aislamiento de seguridad, y los procesos pueden ofrecer búsquedas entre proyectos. Preferir un servicio mediador con allowlist verificable o almacén separado por sandbox; la decisión requiere prueba de autorización y backup.

OpenCode, Codex y Claude Code deben recibir contextos/sesiones separados. En un contenedor, `localhost` apunta al propio contenedor; no equivale al host. Cualquier puente MCP/HTTP requiere autenticación y limitación por proyecto antes de habilitarse.

## Pendiente

Validar modo de conexión Orca, destino, cuotas, networking, persistencia y ciclo de vida antes de crear/provisionar nada.
