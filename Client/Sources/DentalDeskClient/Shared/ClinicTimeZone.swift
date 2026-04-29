import Foundation

/// Zona horaria oficial de la clínica DentalDesk.
///
/// Es la fuente de verdad para cualquier cálculo de "qué día es una cita"
/// en el lado cliente. Debe coincidir con la constante equivalente del
/// backend (`Backend/.../Shared/ClinicTimeZone.swift`).
public enum ClinicTimeZone {
    public static let identifier = "Europe/Madrid"

    public static var timeZone: TimeZone {
        guard let tz = TimeZone(identifier: identifier) else {
            preconditionFailure("Zona horaria \(identifier) no disponible en el sistema")
        }
        return tz
    }

    public static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        calendar.firstWeekday = 2 // Lunes
        return calendar
    }
}
