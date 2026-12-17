# Módulos funcionales

El backend será un monolito modular. Cada módulo posee sus casos de uso, modelo y persistencia; otros módulos consumen contratos públicos, nunca tablas o repositorios privados.

| Módulo | Responsabilidad | Depende de | No debe hacer |
|---|---|---|---|
| Identity | Identidad local, sesiones y vínculo OIDC | Adapters OIDC | Autorizar solo desde UI |
| Workspaces | Espacios personales/familiares, membresía y roles | Identity | Conceder acceso global por pertenecer a una familia |
| Recipes | Agregado principal, autoría, preparación e historial | Workspaces, Ingredients | Invocar directamente proveedores IA |
| Ingredients | Ingredientes, unidades y cantidades | Contratos Recipes | Definir recetas o permisos |
| Cookbooks | Colecciones/recetarios y orden de presentación | Recipes, Workspaces | Ser el propietario implícito de documentos |
| Import | Ingesta, fuente, jobs y estado de revisión | Documents, OCR, AI, Recipes | Sobrescribir originales o guardar extracción sin aprobación |
| Documents | Metadatos, acceso, hash, versión y lifecycle de originales/derivados | Workspaces, storage port | Publicar URLs permanentes |
| AI | Abstracción multiproveedor, coste, contexto y resultados | Import, Integrations | Acoplar el dominio a un proveedor |
| OCR | Extracción OCR por adapter y confianza | Documents, AI opcional | Afirmar exactitud de manuscritos sin benchmark |
| MealPlanning | Menús y asignación de recetas/porciones | Recipes, Workspaces | Modificar la receta fuente al escalar |
| Shopping | Listas de compra y consolidación | MealPlanning, Ingredients | Cambiar unidades sin conversión explícita |
| Nutrition | Estimaciones nutricionales/alérgenos | Recipes, Ingredients, AI opcional | Presentar estimaciones como diagnóstico médico |
| Integrations | Conectores externos, OAuth scopes y webhooks | Import, Documents, Identity | Guardar tokens en recetas o logs |
| Sharing | Compartir recetas, comentarios y valoraciones | Workspaces, Recipes, Identity | Saltarse autorización del recurso |
| Audit | Eventos relevantes y evidencia de acciones | Contratos de módulos | Guardar secretos o documentos completos |

## Límites y dependencias

- `Domain` no depende de ASP.NET Core, EF Core, SQL Server, Angular ni SDKs externos.
- `Application` define casos de uso y puertos; `Infrastructure` implementa puertos.
- Identity establece el actor autenticado; Workspaces resuelve el permiso para el recurso.
- Import coordina etapas usando contratos. OCR/AI devuelven resultado, proveedor, versión/confianza y correlación; un caso de uso de Recipes persiste solo la aprobación humana.
- Documents es la autoridad para el ciclo de vida de archivos; otros módulos guardan referencias opacas y metadatos permitidos.
- Audit recibe eventos minimizados; nunca duplica texto privado de receta/documento sin justificación.
- Las llamadas entre módulos son síncronas inicialmente; eventos internos o background jobs se incorporan cuando una medida de carga/latencia lo justifique.

## Evolución

Comenzar con límites en ensamblados/proyectos y pruebas de arquitectura. Extraer un módulo a servicio solo con una razón medible (escalado independiente, aislamiento, disponibilidad o equipo autónomo) y ADR aprobado.
