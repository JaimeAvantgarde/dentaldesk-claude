import Vapor

public struct HealthController: RouteCollection {
    public init() {}

    public func boot(routes: RoutesBuilder) throws {
        routes.get("health", use: status)
    }

    func status(req: Request) async throws -> HealthResponse {
        HealthResponse(
            status: "ok",
            service: "DentalDeskAPI",
            timeZone: ClinicTimeZone.identifier,
            timestamp: ISO8601.formatter.string(from: Date())
        )
    }

    public struct HealthResponse: Content {
        public let status: String
        public let service: String
        public let timeZone: String
        public let timestamp: String
    }
}
