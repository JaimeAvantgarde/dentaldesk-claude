import Foundation

public enum AppointmentStatus: String, Codable, CaseIterable, Sendable {
    case pending
    case confirmed
    case cancelled
}
