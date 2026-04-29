import Foundation

/// Agrupa citas por día calendario para consumo en la app.
///
/// Pensado como cache local cuando el endpoint del backend no responde.
///
/// La clave de día se calcula siempre en la zona horaria de la clínica
/// (`ClinicTimeZone`). El `Calendar` que se inyecta sigue siendo útil para
/// decidir reglas calendáricas (locale, firstWeekday) pero su `timeZone` se
/// reemplaza internamente por la de la clínica para garantizar agrupación
/// consistente con independencia del Mac de la recepción.
public struct AppointmentGroupingService: Sendable {
    private let calendar: Calendar

    public init(calendar: Calendar = .current) {
        var clinicCalendar = calendar
        clinicCalendar.timeZone = ClinicTimeZone.timeZone
        self.calendar = clinicCalendar
    }

    public func dayKey(for date: Date) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(
            format: "%04d-%02d-%02d",
            components.year ?? 0,
            components.month ?? 0,
            components.day ?? 0
        )
    }

    public func groupedByDay(_ appointments: [Appointment]) -> [DayGroup] {
        let buckets = Dictionary(grouping: appointments) { dayKey(for: $0.scheduledAt) }
        return buckets
            .map { (key, value) in
                DayGroup(day: key, appointments: value.sorted { $0.scheduledAt < $1.scheduledAt })
            }
            .sorted { $0.day < $1.day }
    }

    public func filter(_ appointments: [Appointment], byStatus status: AppointmentStatus?) -> [Appointment] {
        guard let status = status else { return appointments }
        return appointments.filter { $0.status == status }
    }
}
