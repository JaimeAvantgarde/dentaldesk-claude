import Foundation

public struct AppointmentRemoteDataSource: Sendable {
    public let api: APIClient

    public init(api: APIClient) {
        self.api = api
    }

    public func fetchAll(filterStatus: AppointmentStatus?) async throws -> [AppointmentDTO] {
        var query: [URLQueryItem] = []
        if let status = filterStatus {
            query.append(URLQueryItem(name: "status", value: status.rawValue))
        }
        return try await api.get("appointments", query: query)
    }

    public func fetchGroupedByDay(filterStatus: AppointmentStatus?) async throws -> [GroupedAppointmentsDTO] {
        var query: [URLQueryItem] = []
        if let status = filterStatus {
            query.append(URLQueryItem(name: "status", value: status.rawValue))
        }
        return try await api.get("appointments/grouped-by-day", query: query)
    }

    public func create(_ request: CreateAppointmentRequestDTO) async throws -> AppointmentDTO {
        try await api.post("appointments", body: request)
    }

    public func updateStatus(id: UUID, status: AppointmentStatus) async throws -> AppointmentDTO {
        let body = UpdateStatusRequestDTO(status: status.rawValue)
        return try await api.patch("appointments/\(id.uuidString)/status", body: body)
    }

    public func ping() async -> Bool {
        do {
            let code = try await api.head("health")
            return (200..<300).contains(code)
        } catch {
            return false
        }
    }
}
