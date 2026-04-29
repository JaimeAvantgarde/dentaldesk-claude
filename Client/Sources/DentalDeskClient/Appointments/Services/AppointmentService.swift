import Foundation

public struct AppointmentService: Sendable {
    public let repository: AppointmentRepository
    public let grouping: AppointmentGroupingService

    public init(
        repository: AppointmentRepository,
        grouping: AppointmentGroupingService = AppointmentGroupingService()
    ) {
        self.repository = repository
        self.grouping = grouping
    }

    public func loadAppointments(filterStatus: AppointmentStatus?) async throws -> [Appointment] {
        try await repository.fetchAll(filterStatus: filterStatus)
    }

    public func loadGroupedByDay(filterStatus: AppointmentStatus?) async throws -> [DayGroup] {
        try await repository.fetchGroupedByDay(filterStatus: filterStatus)
    }

    public func groupLocally(_ appointments: [Appointment]) -> [DayGroup] {
        grouping.groupedByDay(appointments)
    }

    public func create(patientName: String, dentistName: String, scheduledAt: Date, reason: String) async throws -> Appointment {
        try await repository.create(
            patientName: patientName,
            dentistName: dentistName,
            scheduledAt: scheduledAt,
            reason: reason
        )
    }

    public func updateStatus(id: UUID, status: AppointmentStatus) async throws -> Appointment {
        try await repository.updateStatus(id: id, status: status)
    }
}
