import Foundation

public enum AppointmentStatus: String, Codable, CaseIterable, Sendable {
    case pending
    case confirmed
    case cancelled

    public var displayName: String {
        switch self {
        case .pending: return "Pendiente"
        case .confirmed: return "Confirmada"
        case .cancelled: return "Cancelada"
        }
    }
}
