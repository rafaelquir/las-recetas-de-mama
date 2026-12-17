# Arquitectura

## Estado y principios

La arquitectura de referencia indicada por el propietario es un **Modular Monolith** con **Clean Architecture**, Angular/TypeScript, ASP.NET Core/.NET 10/C#, EF Core y SQL Server. Es una dirección de diseño, no evidencia de aplicaciones o infraestructura ya creadas.

Principios:

1. Primero un monolito modular desplegable y comprobable; no microservicios prematuros.
2. Las dependencias apuntan hacia el dominio y los casos de uso. Infraestructura implementa contratos definidos por capas internas.
3. Los módulos exponen contratos propios y no acceden a almacenamiento interno de otros módulos.
4. Identity y Workspaces establecen autorización en backend. Un usuario puede pertenecer a varios espacios; pertenencia no equivale a acceso global.
5. El original importado es inmutable; extracción/OCR/IA genera derivados auditables y revisables.
6. Proveedores externos se encapsulan detrás de puertos/adapters intercambiables.
7. El almacenamiento, logs, cachés y backups no deben convertirse en vía de acceso entre proyectos o usuarios.

## Vista lógica

```mermaid
flowchart TD
  Browser[Angular standalone UI] -->|HTTPS REST / OpenAPI| API[ASP.NET Core API]
  API --> App[Application use cases]
  App --> Domain[Domain modules]
  App --> Ports[Ports: persistence, identity, documents, AI]
  Ports --> Infra[Infrastructure adapters]
  Infra --> SQL[(SQL Server)]
  Infra --> Blob[(Private document storage)]
  Infra --> IdP[OIDC providers]
  App --> Jobs[In-process background processing initially]
  Jobs --> OCR[OCR adapter]
  Jobs --> AI[AI provider adapters]
  App --> Integrations[External import connectors]
```

El diagrama es una propuesta de límites lógicos. No autoriza servicios externos, un broker, almacenamiento cloud ni un proveedor OIDC concreto.

## Frontend

Angular standalone components, TypeScript, Angular Router, Signals para estado local y RxJS para flujos asíncronos. Formularios reactivos y `HttpClient` encapsulado en servicios de acceso a API. Angular Material y Tailwind son una **propuesta pendiente de evaluación**, no una dependencia decidida.

## Backend

ASP.NET Core Web API con OpenAPI, validación, DI, autorización backend y logging estructurado. La versión objetivo indicada es .NET 10. Los casos de uso coordinan módulos; el dominio no depende de EF Core, SQL Server ni proveedores AI/OIDC.

## Módulos

Responsabilidades, límites y dependencias: [docs/functional-modules.md](docs/functional-modules.md). Modelo conceptual: [docs/data-model.md](docs/data-model.md).

## Persistencia y documentos

SQL Server es la tecnología de base de datos acordada. El esquema y la instancia no están creados ni elegidos. Documentos originales se almacenan privados y fuera de las tablas relacionales salvo metadatos; la ubicación/retención debe aprobarse antes de implementar. Las migraciones se versionan y prueban; nunca se ejecutan contra producción sin procedimiento de backup y reversión.

## Decisiones

El índice [docs/adr/README.md](docs/adr/README.md) registra el estado de cada ADR y las cuestiones que aún requieren validación.
