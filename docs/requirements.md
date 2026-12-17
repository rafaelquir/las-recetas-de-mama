# Requisitos

## Estado y procedencia

Este documento consolida el alcance expresado por el propietario en el kickoff y la Fase 01A. No representa una aceptación de todos los conectores o servicios externos. Los requisitos funcionales se mantienen sujetos a priorización y validación de producto.

## Requisitos funcionales futuros

### Recetas

- Crear, copiar/pegar, consultar y editar recetas manualmente.
- Ingredientes con cantidades/unidades, pasos, tiempos, porciones, dificultad, país/región, categorías y etiquetas.
- Historia familiar, autoría original, favoritos, comentarios, valoraciones, historial de modificaciones, duplicados, fotos/vídeo y documentos originales.
- Información nutricional estimada y alérgenos sujetos a revisión; no presentarlos como diagnóstico médico.
- Recetarios personales, familiares y compartidos con acceso por Workspace.
- Ajustar cantidades por comensales, organizar menús y generar listas de compra.
- Exportar libros de recetas en PDF.

### Importación y documentos

- Archivos locales: texto, PDF, Word e imágenes/fotografías.
- Enlaces web; recetas manuscritas como escenario avanzado.
- Correo electrónico y dictado por voz son capacidades futuras sujetas a decisiones de privacidad y UX.
- Dropbox, OneDrive, Google Drive y SharePoint están en el alcance deseado; otros conectores pueden añadirse después.
- OCR/extracción estructurada mediante IA; la persona usuaria debe revisar los resultados antes de guardarlos.
- Conservar el original con procedencia, versión y estado de procesamiento.

### IA

- Multiproveedor, con control de costes y extracción revisable.
- El MVP debe permitir el flujo manual sin depender de un proveedor IA de pago.
- Ideas futuras: clasificación, búsqueda semántica, traducción, sustituciones, planificación, recomendaciones por ingredientes, reconocimiento de imágenes y asistente culinario.
- RAG solo si una evaluación demuestra que aporta valor frente a búsqueda más sencilla.

### Localización y acceso

- ES, EN y FR; interfaz responsive y PWA futura.
- Identidad multiproveedor OIDC como dirección; proveedores concretos pendientes.
- Usuarios y Workspaces personales/familiares con invitaciones, roles y autorización backend.

## Requisitos no funcionales

- Privacidad por defecto, mínimo privilegio y separación de datos por Workspace.
- No exponer documentos originales ni secretos en logs, Git, backups sin protección o exportaciones no autorizadas.
- API REST/OpenAPI, validación, logging estructurado, pruebas unitarias e integración.
- Migraciones de SQL Server controladas, backup y restauración demostrables.
- Añadir proveedores mediante adapters con scopes mínimos y pruebas de revocación.
- Diseño mantenible como Modular Monolith; no desplegar microservicios sin necesidad probada.
- Compatibilidad entre entornos fijada mediante versiones y pruebas de build.

## Primer flujo de aceptación

Una persona autorizada crea una receta manual desde Angular; la API valida y persiste receta, ingredientes y pasos en SQL Server; después la consulta y edita. Deben verificarse respuestas/errores, autorización, estado persistido y pruebas del API/frontend. No existe aún implementación de este flujo.

## Pendientes

Unidades canónicas y conversiones, política de duplicados, formatos máximos, retención, permisos familiares detallados, métricas objetivo, criterio de alergias/nutrición, idiomas de OCR y priorización de conectores.
