import Foundation

public enum AppointmentMappingError: Error, Equatable {
    case invalidDate(String)
    case invalidStatus(String)
    case invalidId(String)
}

public struct AppointmentMapper: Sendable {
    private let grouping: AppointmentGroupingService

    public init(grouping: AppointmentGroupingService = AppointmentGroupingService()) {
        self.grouping = grouping
    }

    public func toDomain(_ dto: AppointmentDTO) throws -> Appointment {
        guard let id = UUID(uuidString: dto.id) else {
            throw AppointmentMappingError.invalidId(dto.id)
        }
        guard let scheduledAt = ClientISO8601.formatter.date(from: dto.scheduledAt) else {
            throw AppointmentMappingError.invalidDate(dto.scheduledAt)
        }
        guard let createdAt = ClientISO8601.formatter.date(from: dto.createdAt) else {
            throw AppointmentMappingError.invalidDate(dto.createdAt)
        }
        guard let updatedAt = ClientISO8601.formatter.date(from: dto.updatedAt) else {
            throw AppointmentMappingError.invalidDate(dto.updatedAt)
        }
        guard let status = AppointmentStatus(rawValue: dto.status) else {
            throw AppointmentMappingError.invalidStatus(dto.status)
        }
        return Appointment(
            id: id,
            patientName: dto.patientName,
            dentistName: dto.dentistName,
            scheduledAt: scheduledAt,
            status: status,
            reason: dto.reason,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    public func toDayGroup(_ dto: GroupedAppointmentsDTO) throws -> DayGroup {
        let appointments = try dto.appointments.map(toDomain)
        // El día siempre se computa en zona horaria de la clínica a partir de
        // la cita representativa, sin confiar en el `day` que llega del
        // servidor: blindamos el cliente frente a respuestas históricas o
        // versiones del backend con bugs de zona horaria.
        let day: String
        if let reference = appointments.first {
            day = grouping.dayKey(for: reference.scheduledAt)
        } else {
            day = dto.day
        }
        return DayGroup(day: day, appointments: appointments)
    }
}
