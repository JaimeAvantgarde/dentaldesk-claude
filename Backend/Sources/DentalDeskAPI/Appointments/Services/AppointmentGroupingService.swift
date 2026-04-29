import Foundation

/// Agrupa una lista de citas por el día calendario en el que se programan.
/// Devuelve una lista ordenada cronológicamente por día para uso del endpoint
/// `GET /appointments/grouped-by-day`.
///
/// La clave de día se calcula siempre en la zona horaria de la clínica
/// (`ClinicTimeZone`), independientemente de la zona horaria del proceso.
public struct AppointmentGroupingService: Sendable {
    private let dayKeyFormatter: DateFormatter

    public init() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = ClinicTimeZone.calendar
        formatter.timeZone = ClinicTimeZone.timeZone
        self.dayKeyFormatter = formatter
    }

    public func groupedByDay(_ appointments: [Appointment]) -> [(day: String, appointments: [Appointment])] {
        let buckets = Dictionary(grouping: appointments) { appointment in
            dayKeyFormatter.string(from: appointment.scheduledAt)
        }
        return buckets
            .map { (day: $0.key, appointments: $0.value.sorted(by: { $0.scheduledAt < $1.scheduledAt })) }
            .sorted { $0.day < $1.day }
    }

    public func dayKey(for date: Date) -> String {
        dayKeyFormatter.string(from: date)
    }
}
