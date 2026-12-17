# Skills y herramientas de agentes

## Estado

No hay un catálogo de skills específico de la aplicación. `.atl/skill-registry.md` y `.atl/skill-registry.cache.json` son metadatos locales generados por Gentle AI; no son dependencias del producto ni instrucciones para incluir secretos.

## Política

- Antes de una tarea especializada, consultar el registro disponible en el entorno y cargar solo la skill que corresponda a esa tarea.
- La skill `orca-per-workspace-env` aplica a recetas de entorno por Workspace de Orca; su existencia no autoriza a provisionar VMs, Docker, hosts ni servicios.
- Las skills instaladas globalmente pueden contener rutas o preferencias del equipo local. No copies su caché al código del producto.
- Registrar en ADR la adopción de una herramienta persistente o de un plugin que afecte al equipo. Mantener instrucciones agnósticas al agente cuando sea posible.

## Pendiente

Definir si el equipo necesita skills propias para arquitectura del dominio, revisión de seguridad o importadores. No se crean skills de aplicación en esta fase.
