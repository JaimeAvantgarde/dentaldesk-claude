import XCTVapor
@testable import DentalDeskAPI

final class ISO8601SerializationTests: XCTestCase {
    var app: Application!

    override func setUp() async throws {
        app = try await Application.make(.testing)
        try await configure(app)
    }

    override func tearDown() async throws {
        try await app.asyncShutdown()
        app = nil
    }

    func test_scheduledAt_isISO8601_withFractionalSeconds() async throws {
        try await app.test(.GET, "appointments") { res async throws in
            let body = res.body.string
            // Buscamos al menos un campo scheduledAt con formato ISO-8601.
            // Ej: "scheduledAt":"2026-04-29T08:00:00.000Z"
            let pattern = #""scheduledAt":"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z""#
            let regex = try NSRegularExpression(pattern: pattern)
            let range = NSRange(body.startIndex..<body.endIndex, in: body)
            let matches = regex.numberOfMatches(in: body, range: range)
            XCTAssertGreaterThan(matches, 0, "scheduledAt debe serializarse como ISO-8601 con milisegundos y Z")
        }
    }

    func test_createdAndReturned_dateRoundTripsCleanly() async throws {
        let iso = "2026-09-10T14:00:00.000Z"
        let body = CreateAppointmentRequestDTO(
            patientName: "Round Trip",
            dentistName: "Dra. ISO",
            scheduledAt: iso,
            status: nil,
            reason: "Round trip"
        )

        try await app.test(
            .POST,
            "appointments",
            beforeRequest: { req in try req.content.encode(body) },
            afterResponse: { res async throws in
                let dto = try res.content.decode(AppointmentDTO.self)
                XCTAssertEqual(dto.scheduledAt, iso)
            }
        )
    }
}
