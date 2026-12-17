# Instrucciones para agentes

## Alcance y estado

- El objetivo es una plataforma para recetas personales y familiares; consulta `docs/requirements.md` y `docs/functional-modules.md` antes de implementar.
- El sistema está en fundación documental. No supongas que existen aplicaciones, API, modelos, migraciones, contenedores o servicios de este proyecto.
- Sigue `PLANIFICACION.md` y los ADRs. Un ADR marcado como propuesta o con decisiones pendientes no autoriza a inventar su resolución.

## Comunicación formativa

El proyecto tiene un propósito formativo. Para cada funcionalidad explica en español: qué se desarrollará, para qué sirve, por qué se eligió la tecnología y qué alternativas existen; archivos afectados; funcionamiento del código; comunicación Angular/API y API/SQL Server; pruebas; diagnóstico de errores; buenas prácticas y reversión. Mantén identificadores, nombres de código y convenciones técnicas en inglés.

## Desarrollo Agent First

- El propietario establece objetivos y aprueba decisiones relevantes; el agente analiza, propone y ejecuta solo el alcance autorizado.
- Divide trabajo en cambios pequeños con criterios de aceptación y evidencia. Revisa cambios generados y no delegues al agente la aprobación de cambios críticos, accesos, migraciones o despliegues.
- Usa pruebas para verificar resultados; el texto producido por IA no constituye evidencia de que una funcionalidad opere.
- Registra decisiones aprobadas y pendientes en ADR. No conviertas una propuesta de este repositorio en decisión aprobada sin confirmación.
- Nunca permitas que un agente acceda a otro proyecto, base, vault o secreto por compartir host, volumen o memoria.

## Arquitectura

- La dirección es Angular standalone y TypeScript más ASP.NET Core/.NET 10 en C#, EF Core y SQL Server.
- Mantén un Modular Monolith y dependencias hacia dentro de Clean Architecture. No introduzcas microservicios, colas, brokers o proveedores sin necesidad demostrada y ADR.
- Los módulos se comunican mediante contratos explícitos; no acceden directamente a las tablas/repositorios internos de otros módulos.
- Las funciones de IA/OCR son asistivas: conserva el original y exige revisión humana antes de aceptar datos extraídos.

## Seguridad y datos

- No incluyas secretos, tokens, credenciales, documentos familiares, dumps ni datos personales reales en Git, prompts, fixtures o logs.
- No uses bases de datos, servicios, volúmenes o credenciales de otros proyectos. La instancia SQL Server existente no es automáticamente la base de desarrollo de recetas.
- Aplica autorización en el backend por usuario y Workspace; la separación visual del frontend no es control de acceso.
- No montes el socket Docker, el HOME completo ni credenciales del host en sandboxes.
- No alteres backups, servicios, firewall, DNS, Docker, bases de datos o infraestructura compartida sin autorización específica.
- No guardes observaciones de Engram si `mem_current_project` no identifica inequívocamente `las-recetas-de-mama`; usa consultas explícitamente acotadas para lecturas y detén escrituras si hay discrepancia.

## Desarrollo y verificación

- Mantén el código y los nombres técnicos en inglés; documentación y explicaciones del proyecto en español.
- Para cambios de comportamiento, usa pruebas primero cuando exista un runner determinista pertinente; verifica el resultado a través de interfaces públicas.
- Ejecuta solo comandos soportados por las versiones instaladas y documenta cualquier comprobación que no pueda realizarse.
- No crees ramas, commits, remotos ni PRs sin autorización expresa.
- Mantén `.atl/` como metadatos locales generados por herramientas, salvo decisión futura documentada.

## Fuentes de verdad

1. Requisitos aprobados: `docs/requirements.md`.
2. Arquitectura y decisiones: `ARCHITECTURE.md` y `docs/adr/`.
3. Secuencia y aceptación: `PLANIFICACION.md` y `ROADMAP.md`.
4. Código existente, cuando se cree, y evidencia de pruebas.

Ante contradicciones, no migres ni cambies datos automáticamente: documenta la diferencia y solicita decisión al propietario.
