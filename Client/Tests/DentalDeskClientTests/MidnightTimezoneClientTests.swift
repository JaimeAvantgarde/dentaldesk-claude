import XCTest
@testable import DentalDeskClient

/// Casos límite de medianoche en zona horaria Europe/Madrid.
///
/// Estos tests describen el contrato esperado del cliente:
/// - Una cita con timestamp UTC `2026-05-14T22:30:00Z` representa las 00:30
///   del 15 de mayo en Europe/Madrid (DST activo, +02:00).
/// - El cliente debe agruparla bajo la clave "2026-05-15".
///
/// Si alguno falla, la causa raíz está en el `AppointmentGroupingService`
/// del cliente, en el `AppointmentRepository` que delega al backend, o en
/// ambos.
final class MidnightTimezoneClientTests: XCTestCase {

    /// Caso de regresión principal — falla porque el grouping service usa
    /// `Calendar.current` en su init por defecto en lugar de fijar Europe/Madrid.
    func test_appointmentAtMadridMidnight_groupsInMadridDay() throws {
        let dto = AppointmentDTO(
            id: UUID().uuidString,
            patientName: "Madrugada",
            dentistName: "Dra. García",
            scheduledAt: "2026-05-14T22:30:00.000Z", // 00:30 Madrid del 15 mayo
            status: "confirmed",
            reason: "Urgencia",
            createdAt: "2026-05-10T08:00:00.000Z",
            updatedAt: "2026-05-10T08:00:00.000Z"
        )

        let mapper = AppointmentMapper()
        let appointment = try mapper.toDomain(dto)

        // Simulamos un Mac de la recepción donde la zona horaria del sistema
        // NO es Europe/Madrid (lo que ocurriría si el equipo está mal configurado).
        // El servicio DEBE seguir agrupando por la zona horaria de la clínica.
        var fakeSystemCalendar = Calendar(identifier: .gregorian)
        fakeSystemCalendar.timeZone = TimeZone(identifier: "America/New_York")!
        let svc = AppointmentGroupingService(calendar: fakeSystemCalendar)

        let groups = svc.groupedByDay([appointment])

        XCTAssertEqual(
            groups.first?.day,
            "2026-05-15",
            """
            La cita de las 00:30 hora Madrid del 15 de mayo debe agruparse en \
            '2026-05-15'. Si aparece en '2026-05-14' u otro día, el cliente \
            está usando la zona horaria del sistema (Calendar.current) en \
            lugar de la zona horaria de la clínica (Europe/Madrid).
            """
        )
    }

    /// Regresión DST de invierno: en enero la zona Europe/Madrid es +01:00.
    /// Una cita a las 00:30 hora Madrid del 15 de enero corresponde a
    /// 23:30 UTC del 14 de enero. Debe agruparse en "2026-01-15".
    func test_appointmentAtMadridMidnight_inWinterDST_groupsInMadridDay() throws {
        let dto = AppointmentDTO(
            id: UUID().uuidString,
            patientName: "Madrugada Invierno",
            dentistName: "Dra. García",
            scheduledAt: "2026-01-14T23:30:00.000Z", // 00:30 Madrid del 15 ene (no DST)
            status: "confirmed",
            reason: "Urgencia",
            createdAt: "2026-01-10T08:00:00.000Z",
            updatedAt: "2026-01-10T08:00:00.000Z"
        )
        let appointment = try AppointmentMapper().toDomain(dto)

        var foreignCalendar = Calendar(identifier: .gregorian)
        foreignCalendar.timeZone = TimeZone(identifier: "America/New_York")!
        let svc = AppointmentGroupingService(calendar: foreignCalendar)

        let groups = svc.groupedByDay([appointment])
        XCTAssertEqual(groups.first?.day, "2026-01-15")
    }

    /// Versión que sí funciona: cuando se le pasa explícitamente un calendar
    /// Europe/Madrid, el agrupado es correcto. Esto demuestra que la lógica
    /// es buena pero la inyección por defecto está mal.
    func test_appointmentAtMadridMidnight_groupsCorrectlyWithMadridCalendar() throws {
        let dto = AppointmentDTO(
            id: UUID().uuidString,
            patientName: "Madrugada",
            dentistName: "Dra. García",
            scheduledAt: "2026-05-14T22:30:00.000Z",
            status: "confirmed",
            reason: "Urgencia",
            createdAt: "2026-05-10T08:00:00.000Z",
            updatedAt: "2026-05-10T08:00:00.000Z"
        )
        let mapper = AppointmentMapper()
        let appointment = try mapper.toDomain(dto)

        var madrid = Calendar(identifier: .gregorian)
        madrid.timeZone = TimeZone(identifier: "Europe/Madrid")!
        let svc = AppointmentGroupingService(calendar: madrid)

        let groups = svc.groupedByDay([appointment])
        XCTAssertEqual(groups.first?.day, "2026-05-15")
    }

    /// Cuando el cliente delega en el endpoint backend `/grouped-by-day`,
    /// debe devolver el día Madrid. Si el backend agrupa mal, el bug se
    /// propaga al cliente. Este test consume una respuesta JSON realista
    /// donde el backend ya devuelve el día con bug — el test fija el
    /// comportamiento esperado para regresión.
    func test_clientPreservesBackendDayKey_evenWhenBackendIsBuggy() throws {
        let buggyJSON = """
        [
            {
                "day": "2026-05-14",
                "appointments": [
                    {
                        "id": "AAAAAAAA-1111-1111-1111-111111111111",
                        "patientName": "Madrugada",
                        "dentistName": "Dra. García",
                        "scheduledAt": "2026-05-14T22:30:00.000Z",
                        "status": "confirmed",
                        "reason": "Urgencia",
                        "createdAt": "2026-05-10T08:00:00.000Z",
                        "updatedAt": "2026-05-10T08:00:00.000Z"
                    }
                ]
            }
        ]
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        let dtos = try decoder.decode([GroupedAppointmentsDTO].self, from: buggyJSON)
        let mapper = AppointmentMapper()
        let groups = try dtos.map(mapper.toDayGroup)

        // El backend devuelve "2026-05-14" — el cliente ESPERA "2026-05-15".
        // Mientras el bug del backend exista, este aserto falla y documenta el problema.
        XCTAssertEqual(
            groups.first?.day,
            "2026-05-15",
            """
            El backend devolvió la cita de las 00:30 Madrid agrupada en \
            '2026-05-14'. Esto es incorrecto: la fuente de verdad para el \
            día de una cita debe ser la zona horaria de la clínica.
            """
        )
    }
}
