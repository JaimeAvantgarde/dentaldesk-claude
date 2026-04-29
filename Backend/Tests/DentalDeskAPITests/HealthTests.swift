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
        try await app.test(.GET, "health") { res async in
            XCTAssertEqual(res.status, .ok)
            XCTAssertTrue(res.body.string.contains("\"status\":\"ok\""))
            XCTAssertTrue(res.body.string.contains("Europe/Madrid"))
        }
    }
}
