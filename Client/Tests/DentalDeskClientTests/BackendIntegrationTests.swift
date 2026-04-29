import XCTest
@testable import DentalDeskClient

/// Tests que decodifican respuestas JSON realistas que el backend produce
/// cuando se ejecuta en local. NO hacen llamadas de red — son tests de
/// contrato sobre la forma del JSON.
final class BackendIntegrationTests: XCTestCase {

    func test_decodesRealisticAppointmentList() throws {
        let json = realisticListJSON.data(using: .utf8)!
        let decoder = JSONDecoder()
        let dtos = try decoder.decode([AppointmentDTO].self, from: json)
        XCTAssertEqual(dtos.count, 3)
        XCTAssertEqual(dtos[0].patientName, "Marta López")
        XCTAssertEqual(dtos[1].status, "pending")
    }

    func test_mapperConvertsRealisticListEndToEnd() throws {
        let json = realisticListJSON.data(using: .utf8)!
        let dtos = try JSONDecoder().decode([AppointmentDTO].self, from: json)
        let mapper = AppointmentMapper()
        let domain = try dtos.map(mapper.toDomain)
        XCTAssertEqual(domain.count, 3)
        XCTAssertEqual(domain[0].status, .confirmed)
        XCTAssertEqual(domain[2].status, .cancelled)
    }

    private let realisticListJSON = """
    [
        {
            "id": "11111111-1111-1111-1111-111111111111",
            "patientName": "Marta López",
            "dentistName": "Dra. García",
            "scheduledAt": "2026-04-29T07:00:00.000Z",
            "status": "confirmed",
            "reason": "Limpieza dental",
            "createdAt": "2026-04-26T08:00:00.000Z",
            "updatedAt": "2026-04-26T08:00:00.000Z"
        },
        {
            "id": "22222222-2222-2222-2222-222222222222",
            "patientName": "Ana Ruiz",
            "dentistName": "Dr. Martínez",
            "scheduledAt": "2026-04-29T09:30:00.000Z",
            "status": "pending",
            "reason": "Revisión anual",
            "createdAt": "2026-04-26T08:00:00.000Z",
            "updatedAt": "2026-04-26T08:00:00.000Z"
        },
        {
            "id": "33333333-3333-3333-3333-333333333333",
            "patientName": "Javier Pérez",
            "dentistName": "Dra. García",
            "scheduledAt": "2026-04-29T14:00:00.000Z",
            "status": "cancelled",
            "reason": "Empaste 2.6",
            "createdAt": "2026-04-26T08:00:00.000Z",
            "updatedAt": "2026-04-26T08:00:00.000Z"
        }
    ]
    """
}
