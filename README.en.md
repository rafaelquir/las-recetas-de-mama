# Las Recetas de Mamá

**Flavors that tell our story.**

[Español](README.md) | English

Las Recetas de Mamá is the design of a platform to preserve, organize, digitize, and share personal and family recipes. It aims to keep each recipe connected to its authorship, story, and original document, including when OCR or AI assists with capture.

> **Actual status: documentation foundation.** The application, API, product database, CI, and functional demo have not been implemented. Capabilities below are planned goals, not available features.

## Problem and goals

Family recipes can be scattered across notes, photographs, documents, and external services, making their source and associated stories easy to lose. The project aims to:

- Organize recipes and cookbooks in personal and family spaces.
- Import documents while preserving originals and provenance.
- Let people review and correct OCR/AI suggestions before accepting them.
- Support search, preservation, and gradual family sharing.
- Apply privacy by default and enforce access control in the backend.

The stated personal motivation is to help preserve family culinary heritage. No unsupported biographical anecdotes or personal results are claimed.

## Planned capabilities

| Area | Planned capabilities |
|---|---|
| Recipes | Manual entry, ingredients/units, steps, times, servings, categories, authorship, history, and revisions |
| Import | Text, files, PDF, Word, photographs, web links, and prioritized cloud connectors |
| Documents | Private originals, versioned derivatives, OCR, and reviewable extraction |
| Family | Personal/family spaces, invitations, roles, shared cookbooks, comments, and favorites |
| Assistance | Serving adjustment, meal planning, shopping lists, translation, and future suggestions |
| Publishing | Future PDF recipe-book export |

See the full [requirements](docs/requirements.md). Planned connectors include Dropbox, OneDrive, Google Drive, and future SharePoint support, with an extensible connector architecture. Email import and voice dictation are also considered, pending privacy and UX decisions. The MVP is designed to work without depending on a paid AI provider.

## Reference architecture

**Planned design; this does not represent deployed services.** Angular consumes an ASP.NET Core REST API. The backend enforces Workspace authorization and coordinates domain modules; EF Core accesses SQL Server. Original documents use a private, provider-independent storage port. OIDC and AI/OCR providers connect through adapters so the domain is not coupled to a vendor.

```mermaid
flowchart LR
  Person[User] --> UI[Angular / TypeScript<br/>standalone, signals, RxJS]
  UI -->|REST / OpenAPI| API[ASP.NET Core Web API<br/>.NET 10 / C#]
  API --> App[Use cases / Clean Architecture]
  App --> Modules[Modular Monolith<br/>Identity · Workspaces · Recipes · Import]
  Modules --> EF[EF Core 10 adapter]
  EF --> DB[(SQL Server<br/>separate environments)]
  Modules --> Docs[Documents port]
  Docs --> Store[(Private document storage<br/>provider pending)]
  Modules --> Auth[OIDC adapters<br/>providers pending]
  Modules --> AI[AI / OCR adapters<br/>human review required]
```

See [ARCHITECTURE.md](ARCHITECTURE.md), [functional modules](docs/functional-modules.md), and the [ADRs](docs/adr/README.md) for boundaries and decisions. No premature microservices are planned.

## Technology direction

| Technology | Status |
|---|---|
| Angular, TypeScript, standalone components | Selected frontend direction; application not yet built |
| Angular Material and Tailwind CSS | UI alternatives to evaluate |
| ASP.NET Core, C#, and .NET 10 | Selected API direction; solution not yet built |
| Entity Framework Core 10 and SQL Server | Target stack; development version/instance still pending alignment |
| Docker and Docker Compose | Reproducible environment direction; sandbox still requires validation |
| Multi-provider OIDC | Approved direction; initial identity provider undecided |
| Multi-provider AI and OCR | Assistive evolution; vendors and quality remain to be evaluated |

Test coverage, performance, availability, and OCR accuracy have not been measured because no application implementation exists.

## Development approach and status

The project follows a formative **Agent First** approach: the owner approves significant decisions; agents help analyze and implement bounded tasks; tests and human review provide evidence. See [the teaching methodology](docs/teaching-methodology.md) and [AGENTS.md](AGENTS.md).

The current stage consolidates documentation and prepares the sandbox. The first planned functional flow is creating, saving, viewing, and editing a recipe manually; it has not been implemented. The [roadmap](ROADMAP.md) and [plan](PLANIFICACION.md) track tasks, dependencies, estimates, and acceptance criteria.

## Documentation

- [Vision and requirements](docs/vision.md) · [Conceptual data model](docs/data-model.md)
- [Security](SECURITY.md) · [Authentication](docs/authentication.md)
- [AI](docs/ai-strategy.md) · [Import](docs/import-strategy.md) · [Testing](docs/testing-strategy.md)
- [Infrastructure](docs/infrastructure.md) · [Sandbox](docs/sandbox.md) · [Teaching methodology](docs/teaching-methodology.md)
- [Git/GitHub workflow](docs/git-workflow.md) · [Effort estimates](docs/effort-estimates.md)

## Author

**Rafael Quiroz Moros**

Senior Microsoft Consultant · Azure Solutions Architect · Software Developer · Microsoft Certified Trainer

[Professional portfolio](https://rafaeljosequiroz.dev) · [GitHub](https://github.com/rafaelquir) · [Repository](https://github.com/rafaelquir/las-recetas-de-mama)

## Privacy

Do not commit real user recipes, family documents, credentials, tokens, database dumps, or private configuration. AI/OCR extraction requires human review; see [SECURITY.md](SECURITY.md) before designing imports, storage, or exports.
