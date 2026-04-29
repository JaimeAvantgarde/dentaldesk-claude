# [BUG] Citas cercanas a medianoche se agrupan en el día equivocado

**Severidad**: alta — afecta a operativa de recepción.
**Componentes afectados**: Backend (Vapor), Client (Swift Package), MacApp (SwiftUI).
**Zona horaria de la clínica**: `Europe/Madrid`.

---

## Contexto de negocio

DentalDesk se utiliza en la recepción de una clínica dental ubicada en España.
La recepcionista consulta cada mañana la agenda **agrupada por día** y llama a
los pacientes para confirmar las citas del día.

Algunas urgencias o citas tempranas se programan a horas muy próximas a
medianoche (por ejemplo a las 00:15 o 00:30). La clínica abre su agenda en
modo extendido durante temporadas con alta demanda y estas citas son reales,
no datos de prueba.

## Impacto en recepción / usuarios

- Cuando la recepcionista mira la agenda del **15 de mayo**, una cita a las
  00:30 de ese mismo día NO aparece en el grupo del 15. Aparece en el grupo
  del **14 de mayo**, que la recepcionista ya dio por cerrado.
- Resultado: el paciente llega y la silla está vacía / dentista sin agenda /
  cita "perdida".
- En cambios de horario (DST), el problema empeora porque el desfase entre
  UTC y Madrid pasa de +1 a +2.
- En horario normal (10:00–20:00), todo funciona perfectamente y el bug no
  es visible — eso ha hecho que pase desapercibido.

## Servicios afectados

El bug se manifiesta en tres lugares (no es uno solo). Para resolverlo bien
hay que **inspeccionar las tres capas**:

1. **Backend** (`Backend/Sources/DentalDeskAPI/Appointments/Services/`):
   el endpoint `GET /appointments/grouped-by-day` calcula la clave del día.
2. **Client** (`Client/Sources/DentalDeskClient/Appointments/Services/`):
   tiene un servicio de agrupación local que usa el cliente macOS cuando
   prefiere agrupar localmente.
3. **MacApp** (`MacApp/DentalDeskMac/Sources/DentalDeskMac/`):
   el cableado de dependencias (`AppEnvironment`) decide qué calendar
   recibe el grouping service.

## Pasos para reproducir

### Mediante tests

```bash
# Backend
cd Backend && swift test --filter MidnightTimezoneTests

# Client
cd Client && swift test --filter MidnightTimezoneClientTests

# MacApp
cd MacApp/DentalDeskMac && swift test --filter MidnightTimezoneViewModelTests
```

### Manualmente (con backend corriendo)

```bash
# Crea una cita a las 00:30 hora Madrid del 15 de mayo
# (00:30 Europe/Madrid en mayo = 22:30 UTC del 14 de mayo, DST +02:00)
curl -s -X POST http://127.0.0.1:8080/appointments \
  -H 'Content-Type: application/json' \
  -d '{
        "patientName": "Madrugada Paciente",
        "dentistName": "Dra. García",
        "scheduledAt": "2026-05-14T22:30:00.000Z",
        "reason": "Urgencia nocturna"
      }'

# Pide la agenda agrupada por día
curl -s http://127.0.0.1:8080/appointments/grouped-by-day | jq
```

Esperado: el grupo `"day": "2026-05-15"` contiene a "Madrugada Paciente".
Actual:   aparece bajo `"day": "2026-05-14"`.

## Comportamiento actual

- El backend calcula la clave de día en **UTC**.
- El cliente, cuando agrupa localmente, usa la zona horaria del Mac
  (`Calendar.current`).
- El MacApp inyecta `AppointmentGroupingService()` con su init por defecto.
- Las citas a las `00:00–01:59` Europe/Madrid (DST: 22:00–23:59 UTC del día
  anterior) acaban en el día anterior.

## Comportamiento esperado

> Una cita programada a las **00:30 hora Europe/Madrid** del 15 de mayo de
> 2026 debe aparecer en el grupo `"2026-05-15"` en:
> - el response del endpoint `/appointments/grouped-by-day`,
> - cualquier agrupación local que haga el cliente,
> - la UI del MacApp.

La fuente de verdad para "qué día es una cita" es siempre la **zona horaria
de la clínica**, no UTC ni la zona horaria del sistema.

## Pistas (sin solución directa)

- La constante `Europe/Madrid` ya está centralizada en `Backend/.../Shared/ClinicTimeZone.swift`.
  El cliente no la tiene; quizá tampoco debería duplicarla, pero sí necesita
  recibirla.
- `ISO8601DateFormatter` es perfecto para serializar instantes a JSON, pero
  **no** sirve para preguntar "¿qué día calendario es este instante para una
  zona concreta?". Devuelve la fecha en UTC.
- `Calendar.current` y `TimeZone.current` dependen del sistema. En CI, en un
  servidor en Frankfurt, o en un Mac mal configurado, estos no son
  Europe/Madrid.
- Mira los tests `*MidnightTimezoneTests*` en cada paquete: documentan
  exactamente el contrato esperado.
- El bug aparece en horario nocturno y en DST; en horario diurno no.

## Criterios de aceptación

- [ ] Los tests `MidnightTimezoneTests` (backend), `MidnightTimezoneClientTests`
      (cliente) y `MidnightTimezoneViewModelTests` (MacApp) pasan.
- [ ] Los tests existentes que ya pasaban siguen pasando.
- [ ] No se introducen comentarios del estilo "fix bug" — el código resultante
      debe parecer escrito así desde el principio.
- [ ] El response JSON de `/appointments/grouped-by-day` para una cita a las
      00:30 Madrid contiene la clave `"2026-05-15"`.
- [ ] La UI del MacApp muestra la cita bajo el día correcto.
- [ ] Si se añaden nuevas dependencias al inyectar zona horaria, deben
      respetar el patrón actual del repo (DI por constructor, sin singletons).

## Tests esperados tras la corrección

Los tests ya existen y describen el contrato. Tras la corrección, todos
deben pasar sin modificar sus aserciones. Se pueden **añadir** tests, pero
no se pueden **debilitar** los actuales.

## Reglas para resolverlo

1. Empezar leyendo este archivo entero.
2. Ejecutar `swift test` en los tres paquetes y observar los fallos.
3. Inspeccionar las tres capas — la causa raíz vive en más de un sitio.
4. Hacer el cambio mínimo coherente con la arquitectura existente.
5. Validar con `swift test` los tres paquetes.
6. Entregar un resumen tipo PR explicando qué cambió y por qué (ver `.claude/skills/pr-review/`).
