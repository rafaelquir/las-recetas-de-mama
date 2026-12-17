# ADR 014: Internacionalización

- Estado: Aceptada; locales objetivo ES/EN/FR.
- Fecha: 2026-12-17.

## Contexto

La aplicación se diseñará para usuarios hispanohablantes, anglófonos y francófonos, en desktop y móvil.

## Decisión

Separar cadenas traducibles del código, mantener locale para unidades/formato fecha y probar layouts responsive con textos largos. La PWA es evolución futura, no un requisito para el primer scaffold.

## Consecuencias y pendientes

La traducción de recetas de usuario no equivale a traducir UI y requiere trazabilidad/revisión. Definir locale inicial, fallback, formatos de unidad y offline antes de habilitar PWA.
