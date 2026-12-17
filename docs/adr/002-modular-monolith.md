# ADR 002: Modular Monolith

- Estado: Aceptada como dirección por el propietario.
- Fecha: 2026-12-17.

## Contexto

El producto reúne dominio de recetas, usuarios, Workspaces, documentos, importadores e IA; escalar prematuramente a servicios distribuidos incrementaría operación y fallos de consistencia.

## Decisión

Comenzar como una aplicación ASP.NET Core desplegable con módulos de dominio y contratos explícitos. Procesamiento asíncrono se introduce dentro del monolito cuando el flujo lo necesite; servicios separados requieren evidencia de escala, aislamiento o ownership.

## Consecuencias y pendientes

Reduce complejidad operativa y conserva evolución modular. Deben probarse límites entre módulos y evitar tablas/repositorios compartidos sin contrato. Aún no se definieron proyectos/ensamblados internos ni estrategia de jobs.
