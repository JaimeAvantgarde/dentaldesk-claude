import Foundation

public struct AppointmentDTO: Codable, Equatable, Sendable {
    public let id: String
    public let patientName: String
    public let dentistName: String
    public let scheduledAt: String
    public let status: String
    public let reason: String
    public let createdAt: String
    public let updatedAt: String

    public init(
        id: String,
        patientName: String,
        dentistName: String,
        scheduledAt: String,
        status: String,
        reason: String,
        createdAt: String,
        updatedAt: String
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

public struct GroupedAppointmentsDTO: Codable, Equatable, Sendable {
    public let day: String
    public let appointments: [AppointmentDTO]

    public init(day: String, appointments: [AppointmentDTO]) {
        self.day = day
        self.appointments = appointments
    }
}

public struct CreateAppointmentRequestDTO: Codable, Sendable {
    public let patientName: String
    public let dentistName: String
    public let scheduledAt: String   // ISO-8601
    public let status: String?
    public let reason: String

    public init(patientName: String, dentistName: String, scheduledAt: String, status: String?, reason: String) {
        self.patientName = patientName
        self.dentistName = dentistName
        self.scheduledAt = scheduledAt
        self.status = status
        self.reason = reason
    }
}

public struct UpdateStatusRequestDTO: Codable, Sendable {
    public let status: String

    public init(status: String) {
        self.status = status
    }
}
