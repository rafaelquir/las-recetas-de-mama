# Las Recetas de Mamá

**Sabores que cuentan nuestra historia.**

Español | [English](README.en.md)

Las Recetas de Mamá es el diseño de una plataforma para conservar, organizar, digitalizar y compartir recetas personales y familiares. Busca mantener juntas la receta, su autoría e historia y el documento original, incluso cuando se emplean OCR o inteligencia artificial para ayudar con la captura.

> **Estado real: fundación documental.** Aún no se ha implementado la aplicación, la API, una base de datos del producto, CI ni una demostración funcional. Las capacidades descritas a continuación son objetivos previstos, no funcionalidades disponibles.

## Problema y objetivos

Recetas familiares pueden estar dispersas entre notas, fotografías, documentos y servicios externos, con riesgo de perder el origen y la historia asociada. El proyecto pretende:

- Organizar recetas y recetarios en espacios personales y familiares.
- Importar documentos preservando el original y su procedencia.
- Permitir revisar y corregir cualquier dato sugerido por OCR/IA antes de aceptarlo.
- Facilitar la búsqueda, conservación y, gradualmente, el intercambio familiar.
- Mantener privacidad por defecto y control de acceso en el backend.

La motivación del proyecto es contribuir a conservar el patrimonio gastronómico familiar. No se incluyen anécdotas biográficas ni resultados personales no proporcionados.

## Funcionalidades previstas

| Área | Capacidades planificadas |
|---|---|
| Recetas | Creación manual, ingredientes/unidades, pasos, tiempos, porciones, categorías, autoría, historia y versiones |
| Importación | Texto, archivos, PDF, Word, fotografías, enlaces web y conectores cloud priorizados |
| Documentos | Originales privados, derivados versionados, OCR y extracción revisable |
| Familia | Espacios personales/familiares, invitaciones, roles, recetarios compartidos, comentarios y favoritos |
| Asistencia | Ajuste de raciones, planificación de comidas, listas de compra, traducción y sugerencias futuras |
| Publicación | Exportación futura de libros de recetas en PDF |

La lista completa está en [requisitos](docs/requirements.md). Los conectores previstos incluyen Dropbox, OneDrive, Google Drive y SharePoint futuro, además de proveedores extensibles. También se contemplan correo electrónico y dictado por voz, pendientes de decisiones de privacidad y UX. El MVP se diseña para funcionar sin depender de un proveedor IA de pago.

## Arquitectura de referencia

**Diseño previsto; no representa servicios implementados.** Angular consume una API REST ASP.NET Core. El backend aplica autorización por Workspace y coordina módulos de dominio; EF Core accede a SQL Server. Documentos originales se almacenan en un destino privado desacoplado. OIDC y proveedores de IA/OCR se conectan mediante adapters, sin acoplar el dominio a un proveedor.

```mermaid
flowchart LR
  Person[Persona usuaria] --> UI[Angular / TypeScript<br/>standalone, signals, RxJS]
  UI -->|REST / OpenAPI| API[ASP.NET Core Web API<br/>.NET 10 / C#]
  API --> App[Casos de uso / Clean Architecture]
  App --> Modules[Modular Monolith<br/>Identity · Workspaces · Recipes · Import]
  Modules --> EF[EF Core 10 adapter]
  EF --> DB[(SQL Server<br/>entornos separados)]
  Modules --> Docs[Documents port]
  Docs --> Store[(Private document storage<br/>provider pending)]
  Modules --> Auth[OIDC adapters<br/>providers pending]
  Modules --> AI[AI / OCR adapters<br/>human review required]
```

La arquitectura completa y los límites entre módulos están en [ARCHITECTURE.md](ARCHITECTURE.md), [módulos funcionales](docs/functional-modules.md) y los [ADR](docs/adr/README.md). No se plantean microservicios prematuros.

## Tecnologías

| Tecnología | Estado |
|---|---|
| Angular, TypeScript, standalone components | Seleccionados para el frontend; aplicación pendiente |
| Angular Material y Tailwind CSS | Alternativas de UI por evaluar |
| ASP.NET Core, C# y .NET 10 | Seleccionados para la API; solución pendiente |
| Entity Framework Core 10 y SQL Server | Stack objetivo; versión/instancia de desarrollo pendientes de alinear |
| Docker y Docker Compose | Dirección para entornos reproducibles; sandbox pendiente de validar |
| OIDC multiproveedor | Dirección aprobada; IdP inicial por decidir |
| IA multiproveedor y OCR | Evolución asistiva; proveedores y calidad por evaluar |

No se han medido cobertura, rendimiento, disponibilidad ni precisión OCR: no hay implementación con la que obtener esas métricas.

## Metodología y estado

El proyecto sigue una metodología **Agent First** con objetivo formativo: el propietario aprueba decisiones relevantes; agentes ayudan a analizar e implementar tareas acotadas; pruebas y revisión humana aportan evidencia. El flujo educativo se describe en [docs/teaching-methodology.md](docs/teaching-methodology.md) y las reglas de contribución en [AGENTS.md](AGENTS.md).

La fase actual consolida documentación y prepara el sandbox. El primer flujo funcional previsto es crear, guardar, consultar y editar una receta manual; todavía no está implementado. El [roadmap](ROADMAP.md) y [planificación](PLANIFICACION.md) mantienen tareas, dependencias, estimaciones y criterios de aceptación.

## Documentación

- [Visión y requisitos](docs/vision.md) · [Modelo conceptual](docs/data-model.md)
- [Seguridad](SECURITY.md) · [Autenticación](docs/authentication.md)
- [IA](docs/ai-strategy.md) · [Importación](docs/import-strategy.md) · [Pruebas](docs/testing-strategy.md)
- [Infraestructura](docs/infrastructure.md) · [Sandbox](docs/sandbox.md) · [Metodología formativa](docs/teaching-methodology.md)
- [Flujo Git/GitHub](docs/git-workflow.md) · [Estimaciones](docs/effort-estimates.md)

## Autor

**Rafael Quiroz Moros**

Senior Microsoft Consultant · Azure Solutions Architect · Software Developer · Microsoft Certified Trainer

[Portafolio profesional](https://rafaeljosequiroz.dev) · [GitHub](https://github.com/rafaelquir) · [Repositorio](https://github.com/rafaelquir/las-recetas-de-mama)

## Privacidad

No se deben versionar recetas reales de usuarios, documentos familiares, credenciales, tokens, dumps ni configuraciones privadas. La extracción por IA/OCR requiere revisión humana; consulta [SECURITY.md](SECURITY.md) antes de diseñar importaciones, almacenamiento o exportación.
