import Foundation

public protocol AppointmentRepository: Sendable {
    func fetchAll(filterStatus: AppointmentStatus?) async throws -> [Appointment]
    func fetchGroupedByDay(filterStatus: AppointmentStatus?) async throws -> [DayGroup]
    func create(patientName: String, dentistName: String, scheduledAt: Date, reason: String) async throws -> Appointment
    func updateStatus(id: UUID, status: AppointmentStatus) async throws -> Appointment
}
