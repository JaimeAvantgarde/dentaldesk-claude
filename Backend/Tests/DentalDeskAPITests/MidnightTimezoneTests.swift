import XCTVapor
@testable import DentalDeskAPI

/// Casos límite de medianoche en zona horaria Europe/Madrid.
///
/// Todos estos tests describen el COMPORTAMIENTO ESPERADO de la clínica:
/// una cita a las 00:30 hora Madrid pertenece al día Madrid de esa fecha,
/// independientemente de cómo se serialice internamente el instante en UTC.
///
/// Si alguno falla, hay un bug de zona horaria en la capa de agrupación.
final class MidnightTimezoneTests: XCTestCase {
    var app: Application!

    override func setUp() async throws {
        app = try await Application.make(.testing)
        try await configure(app)
    }

    override func tearDown() async throws {
        try await app.asyncShutdown()
        app = nil
    }

    /// Una cita a las 00:30 del 15 de mayo (Europe/Madrid) corresponde en UTC
    /// al instante 2026-05-14T22:30:00Z (DST activo, +02:00). El backend debe
    /// agruparla bajo la clave "2026-05-15", no bajo "2026-05-14".
    func test_appointmentAt_00_30_Madrid_groupsInMadridDay() async throws {
        let iso = "2026-05-14T22:30:00.000Z" // 00:30 Madrid del 15 de mayo
        let create = CreateAppointmentRequestDTO(
            patientName: "Madrugada Paciente",
            dentistName: "Dra. García",
            scheduledAt: iso,
            status: "confirmed",
            reason: "Urgencia nocturna"
        )

        try await app.test(
            .POST,
            "appointments",
            beforeRequest: { req in try req.content.encode(create) },
            afterResponse: { res in
                XCTAssertEqual(res.status, .created)
            }
        )

        try await app.test(.GET, "appointments/grouped-by-day") { res async throws in
            XCTAssertEqual(res.status, .ok)
            let groups = try res.content.decode([GroupedAppointmentsDTO].self)
            let day15 = groups.first(where: { $0.day == "2026-05-15" })
            XCTAssertNotNil(
                day15,
                """
                La cita de las 00:30 hora Madrid del 15 de mayo debe agruparse en \
                el día '2026-05-15'. Si la encuentras en '2026-05-14', revisa \
                cómo el backend calcula la clave de día.
                """
            )

            let containsPatient = day15?.appointments.contains(where: {
                $0.patientName == "Madrugada Paciente"
            }) ?? false
            XCTAssertTrue(containsPatient, "La cita debe estar en el grupo del 15 de mayo")
        }
    }

    /// Una cita a las 23:45 del 15 de mayo (Europe/Madrid) corresponde en UTC
    /// al instante 2026-05-15T21:45:00Z. Debe seguir agrupada en "2026-05-15"
    /// — este caso suele funcionar bien porque ambas zonas coinciden en la fecha.
    func test_appointmentAt_23_45_Madrid_groupsInMadridDay() async throws {
        let iso = "2026-05-15T21:45:00.000Z"
        let create = CreateAppointmentRequestDTO(
            patientName: "Tarde Paciente",
            dentistName: "Dr. Martínez",
            scheduledAt: iso,
            status: "confirmed",
            reason: "Última cita del día"
        )

        try await app.test(
            .POST,
            "appointments",
            beforeRequest: { req in try req.content.encode(create) },
            afterResponse: { res in
                XCTAssertEqual(res.status, .created)
            }
        )

        try await app.test(.GET, "appointments/grouped-by-day") { res async throws in
            let groups = try res.content.decode([GroupedAppointmentsDTO].self)
            let day15 = groups.first(where: { $0.day == "2026-05-15" })
            XCTAssertNotNil(day15)
            let contains = day15?.appointments.contains(where: { $0.patientName == "Tarde Paciente" }) ?? false
            XCTAssertTrue(contains)
        }
    }

    /// Versión unitaria del bug: invoca directamente al servicio sin pasar por HTTP.
    /// Ayuda a aislar la causa raíz al inspeccionar la cadena de dependencias.
    func test_groupingService_unitTest_midnightAppointmentBelongsToMadridDay() {
        // 00:30 Madrid del 15 de mayo de 2026 (DST → +02:00)
        let calendar = ClinicTimeZone.calendar
        var components = DateComponents()
        components.year = 2026
        components.month = 5
        components.day = 15
        components.hour = 0
        components.minute = 30
        let madridMidnight = calendar.date(from: components)!

        let appointment = Appointment(
            patientName: "Unit",
            dentistName: "Unit",
            scheduledAt: madridMidnight,
            status: .pending,
            reason: "Unit"
        )

        let service = AppointmentGroupingService()
        let groups = service.groupedByDay([appointment])

        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(
            groups.first?.day,
            "2026-05-15",
            """
            La cita pertenece al 15 de mayo en Europe/Madrid. \
            Si el grupo aparece como '2026-05-14', el servicio está usando \
            UTC en vez de la zona horaria de la clínica.
            """
        )
    }
}
