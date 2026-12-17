# Estrategia de importación y documentos

## Pipeline propuesto

1. La persona solicita importar una fuente y el backend verifica autorización del Workspace.
2. Se valida origen, tamaño, formato y política del conector; URL imports requieren defensa SSRF y límites de redirects.
3. Se almacena el original privado con hash y metadata antes de procesarlo.
4. Un `ImportJob` normaliza contenido y registra parser/OCR/provider version.
5. OCR/IA genera `ExtractionCandidate` con confianza, referencias a páginas/campos y errores.
6. Una persona revisa, corrige y aprueba antes de crear/actualizar una Recipe.
7. Se conserva relación original→job→derivados→receta aceptada para trazabilidad.

## Fases de proveedores

MVP: creación manual, texto pegado y archivos locales controlados. Siguiente: PDF/texto/imágenes y extracción revisable. Más adelante, conectores Dropbox, OneDrive, Google Drive, SharePoint y web, uno por uno, con OAuth scopes mínimos y revocación. Mail/voz/manuscritos requieren decisiones de privacidad y calidad.

## Seguridad y operación

Rechazar tipos no permitidos, limitar bytes/páginas/píxeles/tiempo, aislar parsers, usar nombres opacos, no ejecutar macros ni archivos. Evitar lectura de URL arbitraria desde la red interna. Los archivos temporales se eliminan según retención aprobada; logs registran IDs/códigos, no payload.

## Decisiones pendientes

Object storage/local filesystem, cifrado/llaves, límite de formatos, tamaño, virus scanning, job queue (in-process al inicio como propuesta), reintentos/idempotencia, retención de originales y mecanismo de eliminación.
