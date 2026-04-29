import Foundation

public struct AppointmentRepositoryImpl: AppointmentRepository {
    public let remote: AppointmentRemoteDataSource
    public let mapper: AppointmentMapper

    public init(remote: AppointmentRemoteDataSource, mapper: AppointmentMapper = AppointmentMapper()) {
        self.remote = remote
        self.mapper = mapper
    }

    public func fetchAll(filterStatus: AppointmentStatus?) async throws -> [Appointment] {
        let dtos = try await remote.fetchAll(filterStatus: filterStatus)
        return try dtos.map(mapper.toDomain)
    }

    public func fetchGroupedByDay(filterStatus: AppointmentStatus?) async throws -> [DayGroup] {
        let dtos = try await remote.fetchGroupedByDay(filterStatus: filterStatus)
        return try dtos.map(mapper.toDayGroup)
    }

    public func create(
        patientName: String,
        dentistName: String,
        scheduledAt: Date,
        reason: String
    ) async throws -> Appointment {
        let request = CreateAppointmentRequestDTO(
            patientName: patientName,
            dentistName: dentistName,
            scheduledAt: ClientISO8601.formatter.string(from: scheduledAt),
            status: nil,
            reason: reason
        )
        let dto = try await remote.create(request)
        return try mapper.toDomain(dto)
    }

    public func updateStatus(id: UUID, status: AppointmentStatus) async throws -> Appointment {
        let dto = try await remote.updateStatus(id: id, status: status)
        return try mapper.toDomain(dto)
    }
}
