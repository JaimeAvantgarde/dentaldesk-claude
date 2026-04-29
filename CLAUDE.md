# CLAUDE.md — Guía operativa de Claude Code para DentalDesk

Este archivo describe cómo Claude Code debe operar en este monorepo.
Incluye convenciones, atajos, skills y cómo orquestar subagentes.

---

## Estructura

```
Backend/   Vapor 4 — REST API local en 127.0.0.1:8080
Client/    Swift Package consumido por el MacApp
MacApp/    SwiftUI macOS executable
.claude/skills/    skills específicos de Claude Code
.claude/agents/    subagentes especializados
```

Cada paquete es **independiente** (`Package.swift` propio). Cuando
implementes un cambio en el dominio de citas, normalmente toca tres
sitios: `Backend/Appointments/...`, `Client/Appointments/...` y
opcionalmente `MacApp/...`.

---

## Convenciones

- **Lenguaje**: Swift 5.10. `async/await` siempre, sin completion handlers.
- **Sendable**: marca todo struct/protocolo de servicio como `Sendable` cuando
  cruce actores.
- **Dominio puro**: `Domain/` no importa Vapor ni SwiftUI. Sin frameworks de
  red ni UI.
- **DI por constructor**: nada de singletons. El `AppEnvironment` del MacApp
  cablea la cadena.
- **Zona horaria**: existe `ClinicTimeZone.identifier = "Europe/Madrid"` en
  backend. Reutilízalo en lugar de duplicarlo.
- **Errores**: `enum`s tipados, no `NSError`. Mensajes en español orientados
  a recepción.
- **Tests**: XCTest + XCTVapor. Nombres `test_<contexto>_<resultado>`.
  Cualquier helper común vive en el target de test.

---

## Comandos rápidos

```bash
# Levantar backend
cd Backend && swift run Run

# Backend tests
cd Backend && swift test

# Cliente tests
cd Client && swift test

# App macOS (corre como app nativa)
cd MacApp/DentalDeskMac && swift run DentalDeskMac

# App tests
cd MacApp/DentalDeskMac && swift test

# Filtrar un test concreto
cd Client && swift test --filter MidnightTimezoneClientTests
```

---

## Skills disponibles

Las skills viven en `.claude/skills/<nombre>/SKILL.md`. **Invocar mediante
el tool `Skill` cuando aplique.**

| Skill                     | Cuándo usar                                                         |
|---------------------------|---------------------------------------------------------------------|
| `swift-macos-app-builder` | Tocar `MacApp/`: nuevas pantallas, ViewModels, componentes SwiftUI |
| `backend-api-debugging`   | Diagnosticar endpoint que falla, revisar response, logs Vapor      |
| `timezone-bugfix`         | Cualquier bug que huela a fechas/zonas/DST                         |
| `pr-review`               | Antes de cerrar una tarea: checklist + redacción del resumen       |

---

## Subagentes especializados

Disponibles en `.claude/agents/`. Llámalos con la herramienta `Agent` cuando
una tarea encaje con su descripción.

| Subagente              | Cuándo                                                       |
|------------------------|--------------------------------------------------------------|
| `swift-code-reviewer`  | Tras un cambio grande en Swift, antes de pedir aceptación   |
| `backend-reviewer`     | Cambios en rutas, controladores o serialización del backend |
| `test-engineer`        | Diseñar nuevos casos de test o reforzar suite existente     |

Pauta: **un solo subagente por revisión** salvo que haya áreas independientes.

---

## Cómo abordar el ISSUE de zona horaria

1. Lee `ISSUE.md` entero.
2. Ejecuta `swift test` en los tres paquetes y observa qué falla.
3. **Mapea las tres capas**:
   - Backend → `Appointments/Services/AppointmentGroupingService.swift`
   - Client  → `Appointments/Services/AppointmentGroupingService.swift`
   - MacApp  → `App/DentalDeskMacApp.swift` (cableado)
4. Identifica la causa raíz en cada una. No parchees solo el primer sitio.
5. Aplica la skill `timezone-bugfix`.
6. Aplica la skill `pr-review` antes de marcar como hecho.

---

## Antipatrones a evitar

- **No** uses `ISO8601DateFormatter` para calcular días calendario.
- **No** uses `Calendar.current` ni `TimeZone.current` para lógica de
  negocio. Pásalos siempre por DI.
- **No** dupliques el string `"Europe/Madrid"`. Centralízalo.
- **No** introduzcas mocks de backend "como sustituto principal" — siempre
  hay un backend Vapor real que se puede invocar.
- **No** generes Xcode projects nuevos. Todo es SwiftPM.

---

## Checklist antes de entregar

- [ ] `swift test` pasa en `Backend/`, `Client/` y `MacApp/DentalDeskMac/`.
- [ ] El backend arranca con `swift run Run`.
- [ ] `curl http://127.0.0.1:8080/appointments/grouped-by-day` devuelve
      JSON coherente con la zona horaria de la clínica.
- [ ] No hay nuevos `print()` ni `// TODO` huérfanos.
- [ ] El cambio respeta DI por constructor y la separación por capas.
- [ ] El resumen tipo PR contiene: Summary · Root cause · Fix · Tests ·
      Validation.
