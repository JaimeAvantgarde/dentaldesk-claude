# AGENTS.md — Guía operativa para Codex / GPT-5.5 en DentalDesk

Este archivo da a Codex el contexto necesario para operar en el monorepo
DentalDesk. Los archivos `.agents/skills/` complementan estas instrucciones.

---

## Estructura del repositorio

```
Backend/    Vapor 4 — REST API local
Client/     Swift Package consumido por el MacApp
MacApp/     SwiftUI macOS executable
.agents/skills/    skills específicas para Codex
```

Tres `Package.swift` independientes. Una tarea de dominio (citas) toca con
frecuencia los tres paquetes.

---

## Stack y convenciones

- Swift 5.10, Swift Package Manager.
- Vapor 4.92+ para el backend.
- SwiftUI con `App` protocol (`@main`) para el MacApp; ejecutable SPM.
- Persistencia in-memory con actor; sin servicios cloud ni mocks como
  sustituto principal.
- Todas las dates ISO-8601 con milisegundos y `Z`.
- Zona horaria de clínica: `Europe/Madrid`. Está centralizada en
  `Backend/.../Shared/ClinicTimeZone.swift` — reutilízala.
- Tests con XCTest / XCTVapor.

---

## Comandos clave

```bash
# Backend
cd Backend && swift run Run            # arranca en 127.0.0.1:8080
cd Backend && swift test

# Cliente
cd Client && swift test

# App macOS
cd MacApp/DentalDeskMac && swift run DentalDeskMac
cd MacApp/DentalDeskMac && swift test

# Filtros
swift test --filter MidnightTimezoneTests
```

---

## Skills

Las skills viven en `.agents/skills/<nombre>/SKILL.md`. Cada una tiene
frontmatter con nombre y descripción.

| Skill                     | Cuándo usar                                                      |
|---------------------------|------------------------------------------------------------------|
| `swift-macos-app-builder` | Modificar/crear pantallas SwiftUI o ViewModels                  |
| `backend-api-debugging`   | Diagnosticar fallos en endpoints Vapor                          |
| `timezone-bugfix`         | Bug de zona horaria, DST, agrupación por día                    |
| `pr-review`               | Cierre de tarea — checklist y resumen tipo PR                   |

---

## Cómo abordar el ISSUE.md

1. Lee `ISSUE.md` completo.
2. `cd Backend && swift test` — observa qué falla.
3. Repite en `Client/` y `MacApp/DentalDeskMac/`.
4. Identifica la causa raíz en cada capa: backend (UTC), cliente (current
   timezone), macapp (cableado por defecto).
5. Aplica un cambio coherente y mínimo. Reutiliza `ClinicTimeZone`.
6. Vuelve a correr `swift test` en los tres paquetes.
7. Entrega un resumen estilo PR con: Summary · Root cause · Fix · Tests ·
   Validation.

---

## Reglas

- No introduzcas `Calendar.current` ni `TimeZone.current` en lógica de
  negocio. Inyéctalos por DI o usa la zona horaria de la clínica.
- No dupliques `"Europe/Madrid"` como string. Centralízalo.
- No reescribas la arquitectura. Si un cambio se contagia a más de tres
  archivos no relacionados, replantea.
- Mantén los tests existentes verdes. Puedes añadir nuevos tests pero no
  debilitar los actuales.
