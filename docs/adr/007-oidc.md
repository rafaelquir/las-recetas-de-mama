# ADR 007: Autenticación OIDC multiproveedor

- Estado: Aceptada como dirección; proveedor inicial pendiente.
- Fecha: 2026-12-17.

## Contexto

La aplicación contempla usuarios, perfiles y acceso a espacios personales/familiares.

## Decisión

Diseñar Identity para vincular identidades OIDC externas a una identidad local estable; el backend valida token y resuelve actor/permisos. Mantener los protocolos externos detrás de adapters.

## Consecuencias y pendientes

Evita acoplar el dominio a un IdP, pero introduce riesgos de vinculación de cuentas y gestión de sesiones. Elegir proveedor, MFA, recuperación, claims, scopes, logout y política de vínculo tras una evaluación de producto/seguridad. No se ha configurado ningún IdP.
