import XCTVapor
@testable import DentalDeskAPI

final class HealthTests: XCTestCase {
    var app: Application!

    override func setUp() async throws {
        app = try await Application.make(.testing)
        try await configure(app)
    }

    override func tearDown() async throws {
        try await app.asyncShutdown()
        app = nil
    }

    func test_GET_health_returnsOK() async throws {
        try await app.test(.GET, "health") { res async throws in
            XCTAssertEqual(res.status, .ok)
            let payload = try res.content.decode(HealthPayload.self)
            XCTAssertEqual(payload.status, "ok")
            XCTAssertEqual(payload.timeZone, "Europe/Madrid")
            XCTAssertEqual(payload.service, "DentalDeskAPI")
        }
    }

    private struct HealthPayload: Content {
        let status: String
        let service: String
        let timeZone: String
        let timestamp: String
    }
}
