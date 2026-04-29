import Foundation

public struct Appointment: Equatable, Sendable {
    public let id: UUID
    public var patientName: String
    public var dentistName: String
    public var scheduledAt: Date
    public var status: AppointmentStatus
    public var reason: String
    public let createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        patientName: String,
        dentistName: String,
        scheduledAt: Date,
        status: AppointmentStatus,
        reason: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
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
