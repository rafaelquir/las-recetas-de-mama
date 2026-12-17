# Autenticación y autorización

## Dirección aprobada

El objetivo es autenticación OIDC multiproveedor y autorización por Workspace. No se ha elegido proveedor de identidad, tenant, plan ni protocolo de federación concreto.

## Modelo de identidad propuesto

- `User` representa identidad interna estable, no el email de un proveedor.
- Una relación de identidad externa almacena `issuer` + `subject` normalizados; un email verificado puede ser atributo, no clave primaria automática.
- **No vincular cuentas automáticamente solo porque coincida la dirección de correo electrónico.** La vinculación de una nueva identidad externa requiere prueba explícita de control de ambas identidades y una acción confirmada por la persona.
- El backend valida tokens y crea un principal interno. El frontend no toma decisiones finales de acceso.
- Los refresh tokens y secretos de conectores son distintos de los tokens de sesión; su almacenamiento aún no está decidido.

## Autorización por Workspace

Toda operación resuelve actor, Workspace, recurso, acción y pertenencia/rol. La misma política se aplica a lectura, escritura, exportación, download de documentos, búsqueda y background jobs. Un usuario puede tener varias membresías; una membresía no concede acceso a todos los Workspaces.

## Propuesta de roles iniciales

`Owner`, `Editor` y `Viewer` son candidatos, no decisión cerrada. Es necesario definir invitaciones, salida/transferencia de ownership, borrado del Workspace, enlace compartido y gestión de menores/familias antes de implementar.

## Pendientes

Proveedor inicial, login/registro, MFA, recuperación, sesiones, logout global, verificación de email, federación empresarial, claims, límites de sesión y prueba de aislamiento entre dos Workspaces.
