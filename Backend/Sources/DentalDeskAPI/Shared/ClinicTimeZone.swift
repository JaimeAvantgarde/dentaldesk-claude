import Foundation

/// Zona horaria oficial de la clínica DentalDesk.
/// Toda la lógica de negocio relativa a "qué día cae una cita"
/// debe basarse en esta zona horaria, no en UTC ni en la del servidor.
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
