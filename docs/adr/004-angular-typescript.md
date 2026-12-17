# ADR 004: Angular y TypeScript

- Estado: Aceptada como dirección por el propietario.
- Fecha: 2026-12-17.

## Contexto

Se requiere interfaz responsive, formularios, navegación, múltiples idiomas y evolución a PWA.

## Decisión

Usar Angular y TypeScript con standalone components, Router, Signals para estado local, RxJS para flujos asíncronos, Reactive Forms y HttpClient detrás de servicios tipados.

## Consecuencias y pendientes

Angular CLI no está instalado en este repositorio. Material y Tailwind son alternativas propuestas; no instalar ni elegir hasta evaluar accesibilidad, diseño y build con versiones compatibles. Testing runner y estrategia de estado global siguen pendientes.
