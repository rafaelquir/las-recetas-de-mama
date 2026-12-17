# Contribuir

## Antes de cambiar el proyecto

1. Lee `AGENTS.md`, `docs/requirements.md`, `ARCHITECTURE.md` y los ADRs aplicables.
2. Confirma que el trabajo está autorizado y dentro de `PLANIFICACION.md`.
3. No reutilices SQL, secretos, volúmenes, documentos o servicios de otros proyectos.
4. Si el directorio, Git root o proyecto Engram no coinciden, detén escrituras de memoria y aclara el contexto.

## Cambios y pruebas

- Código, clases, propiedades, APIs y comentarios de código usan inglés; documentos y explicaciones al propietario usan español.
- Mantén pruebas y documentación junto al comportamiento que describen.
- Para cambios deterministas, formula una prueba que falle antes del cambio y pase después. Verifica build, tests y enlaces afectados.
- No afirmes que OCR, IA, restauración o permisos funcionan sin una prueba representativa y evidencia reproducible.
- No añadas secretos, datos de recetas reales ni capturas con información personal a fixtures.

## Git

Seguir [docs/git-workflow.md](docs/git-workflow.md). Antes de incorporar cambios, revisar `git status` y stagear únicamente rutas aprobadas. No usar `git add .`/`-A`, force push ni sobrescribir historial. El flujo main/develop no implica que existan reglas de protección o workflows configurados.
