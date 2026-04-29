import Foundation

public enum AppointmentMapperError: Error, Equatable {
    case invalidStatus(String)
    case invalidScheduledAt(String)
}

public struct AppointmentMapper: Sendable {
    public init() {}

    public func toDTO(_ appointment: Appointment) -> AppointmentDTO {
        AppointmentDTO(
            id: appointment.id.uuidString,
            patientName: appointment.patientName,
            dentistName: appointment.dentistName,
            scheduledAt: ISO8601.formatter.string(from: appointment.scheduledAt),
            status: appointment.status.rawValue,
            reason: appointment.reason,
            createdAt: ISO8601.formatter.string(from: appointment.createdAt),
            updatedAt: ISO8601.formatter.string(from: appointment.updatedAt)
        )
    }

    public func toDomain(_ request: CreateAppointmentRequestDTO, now: Date = Date()) throws -> Appointment {
        guard let scheduledAt = ISO8601.formatter.date(from: request.scheduledAt) else {
            throw AppointmentMapperError.invalidScheduledAt(request.scheduledAt)
        }
        let status: AppointmentStatus
        if let raw = request.status {
            guard let parsed = AppointmentStatus(rawValue: raw) else {
                throw AppointmentMapperError.invalidStatus(raw)
            }
            status = parsed
        } else {
            status = .pending
        }
        return Appointment(
            id: UUID(),
            patientName: request.patientName,
            dentistName: request.dentistName,
            scheduledAt: scheduledAt,
            status: status,
            reason: request.reason,
            createdAt: now,
            updatedAt: now
        )
    }

    public func parseStatus(_ raw: String) throws -> AppointmentStatus {
        guard let status = AppointmentStatus(rawValue: raw) else {
            throw AppointmentMapperError.invalidStatus(raw)
        }
        return status
    }
}
