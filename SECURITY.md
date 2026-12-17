# Seguridad

Este archivo resume reglas del producto. La estrategia y los controles pendientes están en [docs/security.md](docs/security.md) y [docs/authentication.md](docs/authentication.md).

- Autorización obligatoria en el backend para cada receta, documento, Workspace y acción compartida.
- Aislamiento por usuario y Workspace; no confiar en IDs ocultos, UI ni filtros enviados por el cliente.
- Nunca versionar tokens, contraseñas, connection strings reales, documentos familiares, datos personales ni dumps.
- Secretos solo mediante un mecanismo aprobado para cada entorno; no se elige aún un gestor.
- Documentos privados: validar tipo/contenido/tamaño, impedir acceso público por defecto y conservar el original sin alterarlo.
- IA/OCR es un procesador no confiable: limitar datos enviados, registrar proveedor/modelo de forma segura y requerir revisión humana.
- Separar development, test y production; ninguna prueba o agente accede a datos de producción.
- Sandbox: usuario sin privilegios, sin Docker socket, sin HOME global ni claves SSH privadas.
- Backups cifrados/protegidos, con restauración probada y permisos mínimos; el procedimiento concreto está pendiente.

Reporta cualquier secreto o dato real expuesto antes de continuar trabajando con él. No lo copies a logs ni a tickets.
