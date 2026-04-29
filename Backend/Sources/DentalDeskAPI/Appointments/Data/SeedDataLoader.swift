import Foundation

/// Generador de datos seed realistas para una clínica dental.
public enum SeedDataLoader {
    public static func appointments(referenceDate: Date = Date()) -> [Appointment] {
        let calendar = ClinicTimeZone.calendar
        let baseStart = calendar.startOfDay(for: referenceDate)

        func make(
            patient: String,
            dentist: String,
            offsetDays: Int,
            hour: Int,
            minute: Int,
            status: AppointmentStatus,
            reason: String
        ) -> Appointment {
            var components = calendar.dateComponents([.year, .month, .day], from: baseStart)
            components.day = (components.day ?? 1) + offsetDays
            components.hour = hour
            components.minute = minute
            components.second = 0
            let date = calendar.date(from: components) ?? baseStart
            let createdAt = calendar.date(byAdding: .day, value: -3, to: date) ?? date
            return Appointment(
                patientName: patient,
                dentistName: dentist,
                scheduledAt: date,
                status: status,
                reason: reason,
                createdAt: createdAt,
                updatedAt: createdAt
            )
        }

        return [
            make(patient: "Marta López", dentist: "Dra. García",
                 offsetDays: 0, hour: 9, minute: 0, status: .confirmed, reason: "Limpieza dental"),
            make(patient: "Ana Ruiz", dentist: "Dr. Martínez",
                 offsetDays: 0, hour: 11, minute: 30, status: .pending, reason: "Revisión anual"),
            make(patient: "Javier Pérez", dentist: "Dra. García",
                 offsetDays: 0, hour: 16, minute: 0, status: .cancelled, reason: "Empaste 2.6"),
            make(patient: "Lucía Fernández", dentist: "Dr. Martínez",
                 offsetDays: 1, hour: 10, minute: 15, status: .confirmed, reason: "Ortodoncia: ajuste"),
            make(patient: "Carlos Sánchez", dentist: "Dra. García",
                 offsetDays: 1, hour: 12, minute: 45, status: .pending, reason: "Endodoncia 4.6"),
            make(patient: "Elena Gómez", dentist: "Dra. García",
                 offsetDays: 2, hour: 9, minute: 30, status: .confirmed, reason: "Implante: revisión"),
            make(patient: "Pablo Torres", dentist: "Dr. Martínez",
                 offsetDays: 2, hour: 17, minute: 0, status: .pending, reason: "Blanqueamiento"),
            make(patient: "Inés Romero", dentist: "Dra. García",
                 offsetDays: 3, hour: 8, minute: 30, status: .confirmed, reason: "Extracción cordal")
        ]
    }
}
