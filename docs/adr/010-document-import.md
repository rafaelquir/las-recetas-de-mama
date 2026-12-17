# ADR 010: Importación y conservación de documentos

- Estado: Aceptada como requisito.
- Fecha: 2026-12-17.

## Contexto

Recetas llegan en textos, PDF, Word, fotos y manuscritos; extracción no debe destruir procedencia ni original.

## Decisión

Conservar original privado e inmutable; crear derivados/versiones asociados a un ImportJob; revisar/corregir extracción humana antes de persistir la Recipe canónica.

## Consecuencias y pendientes

Provee trazabilidad y recuperación, pero requiere lifecycle, almacenamiento privado, validación de archivos y retención. Definir formatos/tamaños, antimalware, OCR, derechos de importación web y consentimiento de proveedor antes de activar conectores.
