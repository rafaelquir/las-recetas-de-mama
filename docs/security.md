# Estrategia de seguridad

## Activos y límites

Activos sensibles: recetas familiares privadas, imágenes/manuscritos, identidad, membresías, tokens de conectores, extracción IA, historial y backups. Los límites principales son usuario → Workspace → recurso, API → almacenamiento documental, backend → proveedor externo y host → sandbox.

## Controles de diseño

- **Autorización**: política backend por acción y recurso; denegación por defecto; no aceptar Workspace arbitrario sin comprobar membresía.
- **OIDC**: validar issuer/audience/nonce/state y rotación; vincular proveedores a una identidad local estable; no confiar en correo como clave única sin política aprobada.
- **Documentos**: almacenamiento privado; comprobar tamaño, extensión, MIME y firma de archivo; nombres internos opacos; límites de páginas/píxeles; cuarentena y análisis antimalware sujetos a evaluación.
- **IA/OCR**: minimizar/redactar datos, proteger contra prompt injection en documentos, restringir herramientas/salida, limitar gasto y permitir revisión humana.
- **Conectores**: OAuth scopes mínimos, almacenamiento de tokens separado y cifrado, revocación, expiración y logs sin credenciales.
- **Secretos**: no en Git, imagen, Compose, prompts o logs; usar el gestor/secret store aprobado por entorno. No se selecciona uno todavía.
- **Logging**: correlación, actor y resultado de autorización sin texto íntegro de receta/documento ni tokens.
- **Backups**: cifrado en reposo, ACL restrictiva, retención y prueba de restauración aislada.
- **Sandbox**: usuario no root, sin `--privileged`, sin socket Docker, sin HOME completo, sin claves SSH privadas y sin acceso a otras bases/proyectos.

## Amenazas específicas

Acceso cruzado entre Workspaces; IDOR; malware/parser bombs; documentos con instrucciones hostiles; SSRF en importación URL; exfiltración por proveedor IA; tokens de conectores; abuso de links compartidos; corrupción de WAL/backup; y cachés/logs que retengan documentos.

## Validación antes de producción

Modelo de amenazas por flujo; pruebas negativas de autorización entre dos Workspaces; límites de carga; análisis de dependencias/secretos; revisión de retención; restauración de backup; y prueba de revocación OIDC/conectores. Las medidas operativas y tiempos de respuesta quedan pendientes.
