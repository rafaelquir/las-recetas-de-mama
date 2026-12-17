# Modelo conceptual de datos

Este es un vocabulario de dominio, no un esquema SQL aprobado ni migración.

## Entidades y relaciones propuestas

- **User**: identidad local estable; puede vincular uno o más sujetos OIDC.
- **Workspace**: ámbito personal o familiar, con propietario, estado y configuración.
- **WorkspaceMembership**: usuario, Workspace, rol, estado e invitación; todas las consultas de datos aplican su autorización.
- **Recipe**: Workspace, título, descripción, autoría original, raciones, tiempos, dificultad, estado e historial.
- **RecipeIngredient**: referencia a Ingredient, cantidad/unidad y orden; valores escalados no alteran la versión fuente.
- **Ingredient**: nombre normalizado y unidad/alias locale-aware; no inferir conversiones sin regla aprobada.
- **RecipeStep**: secuencia, instrucciones y tiempo opcional.
- **Cookbook**: colección con miembros permitidos, portada y orden de recetas.
- **DocumentAsset**: original/derivado, ubicación privada, hash, MIME validado, tamaño, origen, propietario, estado y retención.
- **ImportJob**: tipo/fuente, estado, versión de parser, correlación y actor; no almacenar secretos de proveedor.
- **ExtractionCandidate**: campos, confianza, proveedor/modelo y decisión humana; enlazado a original/job.
- **Category/Tag**: taxonomía por Workspace, con política de nombres y localización pendiente.
- **RecipeRevision**: versión y actor/fecha de cambio; definir granularidad y retención en un ADR antes de implementar.
- **MealPlan/MealPlanEntry**: periodo, Workspace, fecha, porciones y Recipe seleccionada.
- **ShoppingList/ShoppingItem**: lista por Workspace, ingrediente/cantidad/unidad, estado de compra.
- **ShareGrant/Comment/Rating**: compartir solo dentro de reglas de Workspace o enlaces firmados revocables; política externa pendiente.
- **AuditEvent**: actor, acción, recurso, fecha y correlación, con payload minimizado.

## Invariantes propuestas

1. Toda receta/documento tiene un Workspace propietario y una comprobación de autorización.
2. El documento original es inmutable; una transformación produce un asset derivado nuevo.
3. La extracción no se convierte en dato canónico hasta que una persona autorizada la acepte.
4. Un cambio conserva actor y revisión según política que aún debe definirse.
5. No se infiere que dos recetas sean duplicadas solo por título; detección sugiere, la persona decide.

## Por validar

Claves y cardinalidades; borrado/retención; identificadores OIDC; claves de idempotencia; unidades de medida; índices, concurrencia, cifrado/custodia de archivos y auditoría legal. No crear tablas ni migraciones en esta fase.
