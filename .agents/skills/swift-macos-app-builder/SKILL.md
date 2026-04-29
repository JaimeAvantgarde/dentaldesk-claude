---
name: swift-macos-app-builder
description: Construir o modificar la app SwiftUI macOS de DentalDesk — pantallas, ViewModels, componentes, cableado y atajos.
---

# swift-macos-app-builder

## Cuándo invocar

- Añadir o modificar una pantalla en `MacApp/DentalDeskMac/Sources/DentalDeskMac/Screens/`.
- Crear un componente reutilizable en `Components/`.
- Cambiar un ViewModel en `ViewModels/`.
- Cablear nuevas dependencias en `App/DentalDeskMacApp.swift`.

## Reglas

1. **Cada pantalla** se llama `<Nombre>Screen.swift` y va en `Screens/`.
2. **Cada ViewModel** se llama `<Nombre>ViewModel.swift`, en `ViewModels/`,
   `@MainActor`, `final class`, conforma `ObservableObject`.
3. **Inyección de dependencias** por constructor desde el ViewModel hacia
   abajo. No uses `EnvironmentObject` para el dominio.
4. **No** importes Vapor en este target. El target sólo importa
   `DentalDeskClient` y `SwiftUI` (más `Combine` si hace falta).
5. **No** dupliques formatters de fecha en cada vista. Si necesitas uno
   nuevo, créalo en `Components/` o pásalo desde el ViewModel.
6. **Toolbar** sigue el patrón del Dashboard: status indicator a la
   izquierda, acciones primarias a la derecha. Atajos `⌘R` y `⌘N` ya
   reservados.

## Procedimiento sugerido

```text
1. Si la pantalla necesita datos:
   - Crea o reutiliza un ViewModel con @Published.
   - Inyecta el AppointmentService (o uno nuevo si aplica) por init.
2. Construye la View con secciones jerarquizadas (header / content / footer).
3. Estados: idle / loading / loaded / failed → renderiza distinto en cada uno.
4. Cierre del flujo: añade tests del ViewModel en Tests/DentalDeskMacTests/.
```

## Verificación rápida

```bash
cd MacApp/DentalDeskMac
swift build               # debe compilar
swift test                # ViewModel tests deben pasar
swift run DentalDeskMac   # arranca la app real
```

## Errores comunes

- **`Cannot find 'AppointmentService' in scope`**: olvidaste `import DentalDeskClient`.
- **`@StateObject` se reinstancia**: comprueba que el `ViewModel` se crea
  en el `init` del `View` con `_vm = StateObject(wrappedValue: ...)`.
- **Botones de toolbar invisibles en macOS 13**: usa `ToolbarItemGroup`
  con `placement: .primaryAction`.
