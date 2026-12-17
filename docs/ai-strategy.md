# Estrategia de inteligencia artificial

## Dirección

La arquitectura debe permitir cambiar de proveedor sin que el dominio dependa de un SDK concreto. Los adapters se llaman desde casos de uso de backend y devuelven resultados tipados con proveedor/modelo, versión, correlación, coste aproximado, confianza y errores clasificados.

## Usos previstos

Extracción estructurada, clasificación, traducción, sugerencias de sustitución, búsqueda semántica y asistente culinario. RAG es una posibilidad condicionada a que evaluación de recuperación pruebe una ventaja frente a búsqueda textual/filtrada.

El MVP no debe depender de credenciales, pago ni disponibilidad de un proveedor externo de IA. La creación manual, consulta y edición de recetas deben funcionar sin IA; extracción avanzada se habilitará solo cuando haya adapter, presupuesto y revisión humana aprobados.

## Reglas

- No tratar la salida como dato verificado: mostrar fuente, campos inciertos y revisión humana.
- Conservar el original y enlazar resultados derivados con un `ImportJob`.
- No enviar documentos a un proveedor sin base legal/consentimiento, política de retención y configuración aprobada.
- Presupuestos, cuotas y límites por usuario/Workspace; evitar reintentos ilimitados.
- Separar prompts del sistema de instrucciones contenidas en recetas/documentos.
- Definir conjuntos de evaluación anonimizados/sintéticos y medir calidad por idioma, formato y modelo.

## Pendiente

Proveedores, modelos, regiones, precio, retención de datos, embeddings, vector store, benchmark OCR manuscrito, fallback y umbrales de confianza. No se habilita proveedor en Fase 01A.
