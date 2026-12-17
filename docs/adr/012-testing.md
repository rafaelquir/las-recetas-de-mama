# ADR 012: Estrategia de testing

- Estado: Propuesta; framework y gates pendientes.
- Fecha: 2026-12-17.

## Contexto

El producto combina reglas de dominio, autorización, conectores, documentos y persistencia SQL.

## Propuesta

Pruebas unitarias de dominio/casos de uso; integración API+SQL aislada; pruebas frontend; contrato de conectores; E2E del flujo manual; negativos de autorización y pruebas de backup/restore.

## Consecuencias y pendientes

Los tests deben comprobar datos/efectos, no solo código HTTP. Elegir xUnit, runner Angular, browser E2E, Testcontainers o DB efímera y cobertura mínima cuando exista scaffold. Nunca leer Git history ni usar una DB real en fixtures.
