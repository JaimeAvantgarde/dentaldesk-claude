import XCTVapor
@testable import DentalDeskAPI

final class AppointmentsEndpointTests: XCTestCase {
    var app: Application!

    override func setUp() async throws {
        app = try await Application.make(.testing)
        try await configure(app)
    }

    override func tearDown() async throws {
        try await app.asyncShutdown()
        app = nil
    }

    func test_GET_appointments_returnsSeedData() async throws {
        try await app.test(.GET, "appointments") { res async throws in
            XCTAssertEqual(res.status, .ok)
            let dtos = try res.content.decode([AppointmentDTO].self)
            XCTAssertGreaterThanOrEqual(dtos.count, 6, "El seed debe incluir al menos 6 citas")
        }
    }

    func test_GET_appointments_filterByPending_returnsOnlyPending() async throws {
        try await app.test(.GET, "appointments?status=pending") { res async throws in
            XCTAssertEqual(res.status, .ok)
            let dtos = try res.content.decode([AppointmentDTO].self)
            XCTAssertFalse(dtos.isEmpty)
            XCTAssertTrue(dtos.allSatisfy { $0.status == "pending" })
        }
    }

    func test_GET_appointments_filterByConfirmed_returnsOnlyConfirmed() async throws {
        try await app.test(.GET, "appointments?status=confirmed") { res async throws in
            XCTAssertEqual(res.status, .ok)
            let dtos = try res.content.decode([AppointmentDTO].self)
            XCTAssertTrue(dtos.allSatisfy { $0.status == "confirmed" })
        }
    }

    func test_POST_appointments_createsAppointment() async throws {
        let isoDate = "2026-06-12T10:30:00.000Z"
        let body = CreateAppointmentRequestDTO(
            patientName: "Nuevo Paciente",
            dentistName: "Dra. García",
            scheduledAt: isoDate,
            status: nil,
            reason: "Primera visita"
        )

        try await app.test(
            .POST,
            "appointments",
            beforeRequest: { req in
                try req.content.encode(body)
            },
            afterResponse: { res async throws in
                XCTAssertEqual(res.status, .created)
                let dto = try res.content.decode(AppointmentDTO.self)
                XCTAssertEqual(dto.patientName, "Nuevo Paciente")
                XCTAssertEqual(dto.status, "pending")
                XCTAssertFalse(dto.id.isEmpty)
            }
        )
    }

    func test_PATCH_appointmentStatus_updatesStatus() async throws {
        // Crear cita previa
        let isoDate = "2026-06-13T11:00:00.000Z"
        let create = CreateAppointmentRequestDTO(
            patientName: "Patch User",
            dentistName: "Dr. Martínez",
            scheduledAt: isoDate,
            status: nil,
            reason: "Test"
        )
        var createdId: String = ""
        try await app.test(
            .POST,
            "appointments",
            beforeRequest: { req in try req.content.encode(create) },
            afterResponse: { res async throws in
                let dto = try res.content.decode(AppointmentDTO.self)
                createdId = dto.id
            }
        )
        XCTAssertFalse(createdId.isEmpty)

        let update = UpdateStatusRequestDTO(status: "confirmed")
        try await app.test(
            .PATCH,
            "appointments/\(createdId)/status",
            beforeRequest: { req in try req.content.encode(update) },
            afterResponse: { res async throws in
                XCTAssertEqual(res.status, .ok)
                let dto = try res.content.decode(AppointmentDTO.self)
                XCTAssertEqual(dto.status, "confirmed")
            }
        )
    }
}
