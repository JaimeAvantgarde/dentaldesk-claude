---
name: backend-api-debugging
description: Diagnosticar y depurar el backend Vapor de DentalDesk — endpoints, serialización, errores 4xx/5xx, controladores y servicios.
---

# backend-api-debugging

## Cuándo invocar

- Un endpoint devuelve un código inesperado (400/404/500).
- Un test XCTVapor falla con un mensaje confuso.
- La serialización de fechas o JSON no coincide con el contrato esperado.
- El backend no arranca por error de configuración o puerto ocupado.

## Pasos en orden

```text
1. Reproduce con curl en local.
2. Lee logs: `swift run Run` los muestra en stdout.
3. Aísla la capa: Controller → Service → Repository.
4. Ejecuta solo el test fallando: swift test --filter <NombreTest>
5. Si la causa es serialización, comprueba ContentConfiguration en configure.swift.
```

## Comandos útiles

```bash
# Health
curl -i http://127.0.0.1:8080/health

# Listado y filtros
curl -s 'http://127.0.0.1:8080/appointments?status=pending' | jq

# Crear cita y ver respuesta cruda
curl -i -X POST http://127.0.0.1:8080/appointments \
  -H 'Content-Type: application/json' \
  -d '{"patientName":"X","dentistName":"Y","scheduledAt":"2026-04-29T08:00:00.000Z","reason":"R"}'

# Reiniciar puerto si está ocupado
lsof -i :8080
kill -9 <PID>

# Tests de un solo grupo
cd Backend && swift test --filter AppointmentsEndpointTests
```

## Capas y dónde mirar

| Síntoma                          | Mira en                                                |
|----------------------------------|--------------------------------------------------------|
| 400 con cuerpo "Validation"      | `DTOs/AppointmentRequestDTOs.swift` — `Validatable`    |
| 404 al patchear status           | `Controllers/AppointmentsController.swift` parseID     |
| Fechas con formato extraño       | `Shared/ISO8601.swift` y `configure.swift`             |
| Datos seed inesperados           | `Data/SeedDataLoader.swift`                            |
| Response no agrupada             | `Services/AppointmentGroupingService.swift`            |
| TimeZone incorrecta              | `Shared/ClinicTimeZone.swift`                          |

## Reglas

- No añadas mocks "como sustituto principal". Los repositorios son ya
  in-memory y son el contrato real.
- No cambies el formato ISO-8601 sin actualizar también el cliente.
- Cualquier error nuevo del controlador debe ser `Abort(.<status>, reason: ...)`.
- No mezcles validación con lógica de negocio: la primera vive en DTOs,
  la segunda en `Services`.
