import Foundation

public protocol AppointmentRepository: Sendable {
    func all() async throws -> [Appointment]
    func filter(byStatus status: AppointmentStatus) async throws -> [Appointment]
    func find(id: UUID) async throws -> Appointment?
    func create(_ appointment: Appointment) async throws -> Appointment
    func updateStatus(id: UUID, status: AppointmentStatus, now: Date) async throws -> Appointment?
}
