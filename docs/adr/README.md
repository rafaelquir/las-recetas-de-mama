# Architecture Decision Records

Los ADRs capturan dirección, consecuencias y preguntas abiertas; no prueban que la arquitectura esté implementada. `Aceptada` significa que el propietario aprobó esa dirección, no que todos los parámetros estén cerrados. `Propuesta` requiere aprobación o evidencia adicional.

| ADR | Decisión | Estado |
|---|---|---|
| [001](001-monorepo.md) | Monorepo | Aceptada como estructura objetivo |
| [002](002-modular-monolith.md) | Modular Monolith | Aceptada como dirección |
| [003](003-clean-architecture.md) | Clean Architecture | Aceptada como dirección |
| [004](004-angular-typescript.md) | Angular y TypeScript | Aceptada |
| [005](005-aspnetcore-csharp.md) | ASP.NET Core y C# | Aceptada |
| [006](006-efcore-sqlserver.md) | EF Core y SQL Server | Aceptada; versión/instancia pendientes |
| [007](007-oidc.md) | OIDC multiproveedor | Aceptada como dirección |
| [008](008-workspaces.md) | Aislamiento por Workspaces | Aceptada como requisito; modelo de permisos pendiente |
| [009](009-ai-multiprovider.md) | IA multiproveedor | Aceptada como dirección |
| [010](010-document-import.md) | Importación y conservación de originales | Aceptada como requisito |
| [011](011-docker-sandbox.md) | Sandbox Docker | Compose offline y fast-forward probados en dos workspaces; Orca y backup pendientes |
| [012](012-testing.md) | Estrategia de testing | Propuesta; runners pendientes |
| [013](013-secrets.md) | Gestión de secretos | Principios aceptados; mecanismo pendiente |
| [014](014-internationalization.md) | Internacionalización | Aceptada: ES/EN/FR |
| [015](015-backup-recovery.md) | Backup y recuperación | Requisito aceptado; procedimiento pendiente |

Los ADRs no autorizan cambios de infraestructura ni operaciones de datos.
