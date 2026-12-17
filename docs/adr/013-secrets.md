# ADR 013: Gestión de secretos

- Estado: Principios aceptados; mecanismo propuesto pendiente de validación.
- Fecha: 2026-12-17.

## Contexto

OIDC, SQL, AI y conectores necesitan credenciales con ciclos de vida distintos.

## Decisión de principios

No versionar secretos, incluirlos en imágenes, imprimirlos en logs ni compartirlos entre proyectos. Usar mínimo privilegio, credenciales rotables y configuración separada por entorno.

## Pendiente

Elegir secret store de desarrollo/CI/producción y distribución efímera al sandbox. No usar `.env` con credenciales reales como mecanismo final ni transferir el HOME del host.
