# ADR 013: Gestión de secretos

- Estado: Principios aceptados; mecanismo propuesto pendiente de validación.
- Fecha: 2026-12-17.

## Contexto

OIDC, SQL, AI y conectores necesitan credenciales con ciclos de vida distintos.

## Decisión de principios

No versionar secretos, incluirlos en imágenes, imprimirlos en logs ni compartirlos entre proyectos. Usar mínimo privilegio, credenciales rotables y configuración separada por entorno.

## Alcance de F01C.2

La primera imagen y las pruebas de OpenCode no reciben credenciales personales ni credenciales de producción; no copian el HOME del anfitrión ni se conectan al almacén global de Engram. Esto limita esta implementación, pero no selecciona un secret store ni resuelve la distribución futura de credenciales para proveedores de IA o MCP.

## Pendiente

Elegir secret store de desarrollo/CI/producción y distribución efímera al sandbox. No usar `.env` con credenciales reales como mecanismo final ni transferir el HOME del host.
