import Foundation

public struct DayGroup: Equatable, Identifiable, Sendable {
    public let day: String          // YYYY-MM-DD
    public let appointments: [Appointment]

    public var id: String { day }

    public init(day: String, appointments: [Appointment]) {
        self.day = day
        self.appointments = appointments
    }
}
