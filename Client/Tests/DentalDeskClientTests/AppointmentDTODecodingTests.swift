import XCTest
@testable import DentalDeskClient

final class AppointmentDTODecodingTests: XCTestCase {

    func test_decodesAppointmentDTOFromBackendJSON() throws {
        let json = """
        {
            "id": "12345678-1234-1234-1234-1234567890AB",
            "patientName": "Marta López",
            "dentistName": "Dra. García",
            "scheduledAt": "2026-04-29T08:00:00.000Z",
            "status": "confirmed",
            "reason": "Limpieza dental",
            "createdAt": "2026-04-26T08:00:00.000Z",
            "updatedAt": "2026-04-27T10:00:00.000Z"
        }
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        let dto = try decoder.decode(AppointmentDTO.self, from: json)

        XCTAssertEqual(dto.patientName, "Marta López")
        XCTAssertEqual(dto.status, "confirmed")
        XCTAssertEqual(dto.scheduledAt, "2026-04-29T08:00:00.000Z")
    }

    func test_decodesGroupedAppointmentsDTO() throws {
        let json = """
        [
            {
                "day": "2026-04-29",
                "appointments": [
                    {
                        "id": "AAAAAAAA-1111-1111-1111-111111111111",
                        "patientName": "Marta López",
                        "dentistName": "Dra. García",
                        "scheduledAt": "2026-04-29T08:00:00.000Z",
                        "status": "confirmed",
                        "reason": "Limpieza",
                        "createdAt": "2026-04-26T08:00:00.000Z",
                        "updatedAt": "2026-04-26T08:00:00.000Z"
                    }
                ]
            }
        ]
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        let groups = try decoder.decode([GroupedAppointmentsDTO].self, from: json)
        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(groups[0].day, "2026-04-29")
        XCTAssertEqual(groups[0].appointments.first?.patientName, "Marta López")
    }

    func test_mapper_convertsDTOToDomain() throws {
        let dto = AppointmentDTO(
            id: "12345678-1234-1234-1234-123456789012",
            patientName: "Marta López",
            dentistName: "Dra. García",
            scheduledAt: "2026-04-29T08:00:00.000Z",
            status: "confirmed",
            reason: "Limpieza",
            createdAt: "2026-04-26T08:00:00.000Z",
            updatedAt: "2026-04-27T10:00:00.000Z"
        )
        let mapper = AppointmentMapper()
        let domain = try mapper.toDomain(dto)
        XCTAssertEqual(domain.patientName, "Marta López")
        XCTAssertEqual(domain.status, .confirmed)
    }

    func test_mapper_throwsOnInvalidStatus() {
        let dto = AppointmentDTO(
            id: "12345678-1234-1234-1234-123456789012",
            patientName: "X", dentistName: "Y",
            scheduledAt: "2026-04-29T08:00:00.000Z",
            status: "wrong",
            reason: "Z",
            createdAt: "2026-04-26T08:00:00.000Z",
            updatedAt: "2026-04-26T08:00:00.000Z"
        )
        let mapper = AppointmentMapper()
        XCTAssertThrowsError(try mapper.toDomain(dto))
    }
}
