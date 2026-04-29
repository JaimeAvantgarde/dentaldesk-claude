import Foundation

public enum AppointmentMappingError: Error, Equatable {
    case invalidDate(String)
    case invalidStatus(String)
    case invalidId(String)
}

public struct AppointmentMapper: Sendable {
    public init() {}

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
        DayGroup(
            day: dto.day,
            appointments: try dto.appointments.map(toDomain)
        )
    }
}
