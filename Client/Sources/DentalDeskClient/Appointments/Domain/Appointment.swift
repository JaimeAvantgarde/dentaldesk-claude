import Foundation

public struct Appointment: Equatable, Hashable, Identifiable, Sendable {
    public let id: UUID
    public let patientName: String
    public let dentistName: String
    public let scheduledAt: Date
    public let status: AppointmentStatus
    public let reason: String
    public let createdAt: Date
    public let updatedAt: Date

    public init(
        id: UUID,
        patientName: String,
        dentistName: String,
        scheduledAt: Date,
        status: AppointmentStatus,
        reason: String,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.patientName = patientName
        self.dentistName = dentistName
        self.scheduledAt = scheduledAt
        self.status = status
        self.reason = reason
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
