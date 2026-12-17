# ADR 009: Arquitectura de IA multiproveedor

- Estado: Aceptada como dirección; proveedores/modelos pendientes.
- Fecha: 2026-12-17.

## Contexto

OCR, extracción, clasificación y recomendaciones pueden requerir calidad, precio y políticas de datos diferentes.

## Decisión

Encapsular proveedores mediante adapters detrás de casos de uso del backend; devolver resultados tipados, trazables y revisables. El dominio no depende de SDKs comerciales.

## Consecuencias y pendientes

Permite sustitución y control de coste, a cambio de mantener contratos y pruebas por proveedor. Definir región, retención, presupuesto, cuotas, evaluación y datos permitidos. RAG no se agrega hasta demostrar necesidad.
