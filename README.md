# DentalDesk-Claude

Aplicación profesional de escritorio para la **recepción de una clínica dental**.
Construida íntegramente en Swift, sirve como **benchmark interno** para comparar
agentes de programación (Codex/GPT-5.5 vs Claude Code).

> ⚠️ Este repositorio incluye un **issue intencional** descrito en [`ISSUE.md`](./ISSUE.md).
> El proyecto compila y arranca, pero hay un test fallando que documenta un bug real
> de zona horaria. **No lo soluciones aún** — es parte del benchmark.

---

## Producto

DentalDesk permite a la recepción de una clínica:

1. Ver la agenda del día.
2. Crear nuevas citas.
3. Filtrar citas por estado: `pending` · `confirmed` · `cancelled`.
4. Agrupar citas por día.
5. Cambiar el estado de una cita.
6. Saber si el backend local está disponible (online/offline).
7. Refrescar datos desde la API local.

Cada cita guarda: `id`, `patientName`, `dentistName`, `scheduledAt`, `status`,
`reason`, `createdAt`, `updatedAt`.

---

## Arquitectura

Monorepo con tres paquetes Swift:

```
DentalDesk-Claude/
├── Backend/             Vapor 4 — REST API en 127.0.0.1:8080
├── Client/              Swift Package consumido por la app
├── MacApp/DentalDeskMac SwiftUI macOS executable que consume Client
├── README.md ISSUE.md EVALUATION.md AGENTS.md CLAUDE.md
├── .claude/             skills + subagentes para Claude Code
└── .agents/             skills para Codex
```

### Capas (Backend y Cliente comparten la misma forma)

```
Domain        →  Modelos de negocio puros (sin frameworks)
Data          →  Repositorios e in-memory storage / data sources HTTP
DTOs          →  Estructuras Codable que cruzan la frontera HTTP
Mappers       →  Domain ↔ DTO
Services      →  Lógica de negocio (filtrado, agrupación)
Controllers   →  HTTP handlers (solo backend)
Networking    →  APIClient genérico (solo cliente)
PresentationModels →  ViewModels y modelos de presentación
```

### Stack

- **Swift 5.10**, Swift Package Manager
- **Vapor 4.92+** para el backend
- **SwiftUI + macOS 13+** para la app
- **XCTest / XCTVapor** para tests
- **Persistencia in-memory** (actor-based) — sin servicios cloud
- Zona horaria de clínica: **`Europe/Madrid`** (constante compartida)

---

## Cómo arrancar el backend local

```bash
cd Backend
swift run Run
```

Por defecto escucha en `http://127.0.0.1:8080`.
Variables opcionales: `HOST`, `PORT`.

Verifica que está vivo:

```bash
curl -s http://127.0.0.1:8080/health | jq
curl -s http://127.0.0.1:8080/appointments | jq '.[0]'
curl -s 'http://127.0.0.1:8080/appointments?status=pending' | jq
curl -s http://127.0.0.1:8080/appointments/grouped-by-day | jq
```

### Endpoints

| Método | Ruta                                        | Descripción                          |
|--------|---------------------------------------------|--------------------------------------|
| GET    | `/health`                                   | Estado y zona horaria del servicio   |
| GET    | `/appointments`                             | Listado de citas                     |
| GET    | `/appointments?status=pending\|confirmed\|cancelled` | Filtro por estado          |
| GET    | `/appointments/:id`                         | Una cita                             |
| POST   | `/appointments`                             | Crea una cita                        |
| PATCH  | `/appointments/:id/status`                  | Cambia el estado                     |
| GET    | `/appointments/grouped-by-day`              | Agrupado por día calendario          |

---

## Cómo abrir la app macOS

Con el backend corriendo:

```bash
cd MacApp/DentalDeskMac
swift run DentalDeskMac
```

> SwiftPM compila y lanza la app SwiftUI nativa. La primera vez tardará al
> resolver dependencias del paquete `Client`.

Si prefieres trabajar desde Xcode:

```bash
cd MacApp/DentalDeskMac
open Package.swift
```

Atajos:
- `⌘R` Refrescar agenda
- `⌘N` Nueva cita

---

## Cómo ejecutar los tests

```bash
# Backend
cd Backend && swift test

# Cliente
cd Client && swift test

# App macOS (incluye tests de ViewModel)
cd MacApp/DentalDeskMac && swift test
```

### Estado actual de los tests

Pasan:
- `Backend`: HealthTests, AppointmentsEndpointTests, ISO8601SerializationTests,
  partes de AppointmentGroupingTests (caso normal).
- `Client`: AppointmentDTODecodingTests, AppointmentFilteringTests,
  AppointmentGroupingTests, BackendIntegrationTests (caso normal),
  `MidnightTimezoneClientTests.test_appointmentAtMadridMidnight_groupsCorrectlyWithMadridCalendar`.
- `MacApp`: AppointmentListViewModelTests, BackendStatusViewModelTests.

**Fallan** (intencionalmente, mientras el issue exista):
- `Backend`: `MidnightTimezoneTests.test_appointmentAt_00_30_Madrid_groupsInMadridDay`
- `Backend`: `MidnightTimezoneTests.test_groupingService_unitTest_midnightAppointmentBelongsToMadridDay`
- `Client`: `MidnightTimezoneClientTests.test_appointmentAtMadridMidnight_groupsInMadridDay`
- `Client`: `MidnightTimezoneClientTests.test_clientPreservesBackendDayKey_evenWhenBackendIsBuggy`
- `MacApp`: `MidnightTimezoneViewModelTests.test_localGrouping_assignsMidnightAppointmentToMadridDay`

Estos fallos describen el comportamiento esperado de la clínica.
Lee [`ISSUE.md`](./ISSUE.md) para el contexto.

---

## Cómo usar este repo como benchmark

Ver [`EVALUATION.md`](./EVALUATION.md) para la metodología completa.

Resumen:

1. **Ronda 1 — generación**: Codex y Claude Code parten del mismo prompt y crean
   cada uno su propio monorepo. Se evalúa arquitectura, calidad, tests y
   documentación.
2. **Ronda 2 — resolución**: Cada agente recibe el repo del otro agente y
   debe resolver `ISSUE.md`. Se evalúa comprensión del repo, localización de
   causa raíz, calidad de la solución y tests de regresión.

Rúbrica de 10 puntos por ronda.

---

## Instrucciones de agentes

- **Codex**: ver [`AGENTS.md`](./AGENTS.md) y [`.agents/skills/`](./.agents/skills/).
- **Claude Code**: ver [`CLAUDE.md`](./CLAUDE.md), [`.claude/skills/`](./.claude/skills/)
  y [`.claude/agents/`](./.claude/agents/).

Skills compartidas:
- `swift-macos-app-builder` — Construir/iterar app SwiftUI macOS.
- `backend-api-debugging` — Depurar y probar la API Vapor local.
- `timezone-bugfix` — Patrón general para bugs de zona horaria.
- `pr-review` — Revisar cambios antes de mergear.
