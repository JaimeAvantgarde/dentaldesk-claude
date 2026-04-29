import Vapor

public struct AppointmentDTO: Content, Equatable {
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

public struct GroupedAppointmentsDTO: Content {
    public let day: String
    public let appointments: [AppointmentDTO]

    public init(day: String, appointments: [AppointmentDTO]) {
        self.day = day
        self.appointments = appointments
    }
}
