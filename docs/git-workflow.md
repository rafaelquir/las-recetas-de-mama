# Flujo de Git y GitHub

## Ramas objetivo

- `main`: línea estable y candidata a producción.
- `develop`: integración habitual antes de una versión estable.
- `feature/<short-name>`: funcionalidades nuevas hacia `develop`.
- `fix/<short-name>`: correcciones normales hacia `develop`.
- `hotfix/<short-name>`: corrección urgente basada en `main`; después integrar el arreglo a `develop`.
- `chore/<short-name>`, `docs/<short-name>` y `test/<short-name>`: mantenimiento, documentación y pruebas.

Crear ramas adicionales solo cuando exista una tarea que las necesite; esta convención no implica que todas estén creadas.

## Pull Requests y revisión

1. Abrir PR de `feature/*`, `fix/*`, `chore/*`, `docs/*` o `test/*` hacia `develop`.
2. Integrar `develop` hacia `main` mediante PR de release cuando el conjunto de aceptación de la versión esté completo.
3. Las correcciones `hotfix/*` se revisan hacia `main` y después se integran de vuelta en `develop`.
4. GitHub Copilot Review puede aportar hallazgos; la aprobación final corresponde a personas responsables.
5. No se han configurado protecciones, Actions, reglas de aprobación ni secretos del repositorio en esta fase.

## Seguridad y trazabilidad

- Revisar `git status` y diff antes de stagear; añadir rutas explícitas. Nunca usar `git add .` o `git add -A` para esta base documental.
- No versionar `.atl/`, secretos, datos familiares, dumps, archivos de entorno ni documentos de prueba reales.
- No usar `push --force` ni sobrescribir historial. Si el remoto difiere, detenerse y revisar antes de sincronizar.
- Mensajes sugeridos: Conventional Commits (`docs:`, `feat:`, `fix:`, `test:`, `chore:`); la política no reemplaza la revisión del diff.
- Mantener `main` y `develop` en commits compatibles; no usar la rama como mecanismo de backup.

## Estado de configuración

Este archivo define el flujo objetivo. La existencia del remoto, la protección de ramas y la configuración efectiva deben comprobarse con Git/GitHub CLI; no se infieren de esta propuesta.
