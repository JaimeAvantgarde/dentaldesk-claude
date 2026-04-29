import Foundation

public enum AppointmentServiceError: Error, Equatable {
    case notFound(UUID)
    case invalidStatus(String)
    case invalidScheduledAt(String)
}

public struct AppointmentService: Sendable {
    private let repository: AppointmentRepository
    private let mapper: AppointmentMapper
    private let grouping: AppointmentGroupingService
    private let now: @Sendable () -> Date

    public init(
        repository: AppointmentRepository,
        mapper: AppointmentMapper = AppointmentMapper(),
        grouping: AppointmentGroupingService = AppointmentGroupingService(),
        now: @Sendable @escaping () -> Date = { Date() }
    ) {
        self.repository = repository
        self.mapper = mapper
        self.grouping = grouping
        self.now = now
    }

    public func list(filterStatus: AppointmentStatus?) async throws -> [Appointment] {
        if let status = filterStatus {
            return try await repository.filter(byStatus: status)
        }
        return try await repository.all()
    }

    public func get(id: UUID) async throws -> Appointment {
        guard let appointment = try await repository.find(id: id) else {
            throw AppointmentServiceError.notFound(id)
        }
        return appointment
    }

    public func create(_ request: CreateAppointmentRequestDTO) async throws -> Appointment {
        let domain = try mapper.toDomain(request, now: now())
        return try await repository.create(domain)
    }

    public func updateStatus(id: UUID, rawStatus: String) async throws -> Appointment {
        let status = try mapper.parseStatus(rawStatus)
        guard let updated = try await repository.updateStatus(id: id, status: status, now: now()) else {
            throw AppointmentServiceError.notFound(id)
        }
        return updated
    }

    public func groupedByDay(filterStatus: AppointmentStatus?) async throws -> [(day: String, appointments: [Appointment])] {
        let appointments = try await list(filterStatus: filterStatus)
        return grouping.groupedByDay(appointments)
    }
}
