---
name: timezone-bugfix
description: Resolver bugs de zona horaria, DST y agrupación por día. Aplica especialmente a casos cercanos a medianoche en Europe/Madrid.
---

# timezone-bugfix

## Cuándo invocar

- Una cita o evento aparece en el día equivocado.
- Tests con nombre `*MidnightTimezone*` fallan.
- Sospechas que el código mezcla UTC con la zona horaria de la clínica.
- Aparece un fallo solo en cambios de hora (DST).

## Heurística de causa raíz

1. **Serialización ≠ cálculo**. ISO-8601 con `Z` es correcto para mover
   instantes por la red, pero **no** sirve para preguntar "¿qué día calendario
   es este instante en Europe/Madrid?".
2. **`Calendar.current` y `TimeZone.current`** dependen del sistema. En CI
   suelen ser UTC. En un Mac mal configurado, otra cosa. Para lógica de
   negocio, **inyecta** la zona horaria de la clínica.
3. **DST en Europe/Madrid**: invierno = +01:00, verano = +02:00. Una cita
   00:30 Madrid en verano es `T22:30:00Z` del día anterior; en invierno es
   `T23:30:00Z` del día anterior.

## Pasos para arreglar

```text
1. Reproduce el bug con un test (si no existe, escríbelo).
2. Localiza el formatter o calendar que usa UTC/sistema.
3. Sustitúyelo por uno construido con TimeZone(identifier: "Europe/Madrid").
   - En backend: usa ClinicTimeZone.calendar / ClinicTimeZone.timeZone.
   - En cliente/MacApp: pásalo por DI desde el cableado raíz.
4. Verifica los tests. NO debilites aserciones — pasa los tests "subiéndolos".
5. Añade un test extra de DST si no existía (caso enero vs caso julio).
```

## Patrones correctos

```swift
// ✅ correcto: cálculo de día calendario en zona de clínica
var calendar = Calendar(identifier: .gregorian)
calendar.timeZone = TimeZone(identifier: "Europe/Madrid")!
let components = calendar.dateComponents([.year, .month, .day], from: instant)

// ✅ correcto: formatter que respeta zona horaria
let formatter = DateFormatter()
formatter.dateFormat = "yyyy-MM-dd"
formatter.timeZone = TimeZone(identifier: "Europe/Madrid")!
formatter.locale = Locale(identifier: "en_US_POSIX")
```

## Patrones a evitar

```swift
// ❌ ISO8601DateFormatter con .withFullDate calcula la fecha en UTC.
let f = ISO8601DateFormatter()
f.formatOptions = [.withFullDate, .withDashSeparatorInDate]
f.string(from: date)   // Devuelve la fecha UTC, no la local.

// ❌ Calendar.current en lógica de negocio.
let cal = Calendar.current
cal.dateComponents([.year, .month, .day], from: date)   // depende del sistema.

// ❌ Hardcodear el string en varios sitios.
let tz = TimeZone(identifier: "Europe/Madrid")!  // duplicado en 5 archivos.
```

## Verificación

```bash
cd Backend && swift test --filter MidnightTimezoneTests
cd Client  && swift test --filter MidnightTimezoneClientTests
cd MacApp/DentalDeskMac && swift test --filter MidnightTimezoneViewModelTests
```

Los tres deben pasar tras el fix. Si solo pasan dos, hay una capa sin
corregir.

## Casos a probar adicionalmente

- 00:30 hora Madrid en julio (DST +02:00).
- 00:30 hora Madrid en enero (no DST, +01:00).
- 23:45 hora Madrid (no debería romperse: caso de control).
- Cita exactamente en el cambio de hora de marzo y de octubre.
