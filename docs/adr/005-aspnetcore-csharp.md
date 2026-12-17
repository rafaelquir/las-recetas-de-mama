# ADR 005: ASP.NET Core y C#

- Estado: Aceptada; .NET 10 es la versión objetivo indicada por el propietario.
- Fecha: 2026-12-17.

## Contexto

El backend necesita API REST, OpenAPI, DI, validación, autorización, logging estructurado y pruebas.

## Decisión

Usar ASP.NET Core Web API y C# en .NET 10 dentro del Modular Monolith.

## Consecuencias y pendientes

El SDK .NET 10 está presente; no hay solución de aplicación. El CLI EF global es 8.0.10 y debe alinearse al target EF Core 10 mediante herramienta local en la fase de scaffolding. Paquetes, target framework y fecha de soporte se verificarán con fuente oficial antes de crear proyecto.
