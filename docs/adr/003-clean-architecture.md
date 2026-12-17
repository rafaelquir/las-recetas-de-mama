# ADR 003: Clean Architecture

- Estado: Aceptada como dirección por el propietario.
- Fecha: 2026-12-17.

## Contexto

El dominio debe poder probarse sin SQL Server, framework web ni SDKs de proveedores externos.

## Decisión

Separar dominio, casos de uso/aplicación, adapters de infraestructura y entrada API. Las dependencias apuntan hacia adentro; la capa interna declara puertos y la infraestructura los implementa.

## Consecuencias y pendientes

Mejora testabilidad y reemplazo de proveedores, con riesgo de abstracción excesiva. Mantenerla proporcional: no crear interfaces sin consumidor real. Falta precisar estructura de assemblies y reglas arquitectónicas de prueba.
