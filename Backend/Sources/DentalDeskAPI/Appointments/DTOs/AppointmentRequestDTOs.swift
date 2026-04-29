import Vapor

public struct CreateAppointmentRequestDTO: Content, Validatable {
    public let patientName: String
    public let dentistName: String
    public let scheduledAt: String   // ISO-8601
    public let status: String?
    public let reason: String

    public static func validations(_ validations: inout Validations) {
        validations.add("patientName", as: String.self, is: !.empty)
        validations.add("dentistName", as: String.self, is: !.empty)
        validations.add("scheduledAt", as: String.self, is: !.empty)
        validations.add("reason", as: String.self, is: !.empty)
    }
}

public struct UpdateStatusRequestDTO: Content, Validatable {
    public let status: String

    public static func validations(_ validations: inout Validations) {
        validations.add("status", as: String.self, is: .in("pending", "confirmed", "cancelled"))
    }
}
