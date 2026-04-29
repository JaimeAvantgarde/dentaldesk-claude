import XCTVapor
@testable import DentalDeskAPI

final class AppointmentGroupingTests: XCTestCase {
    var app: Application!

    override func setUp() async throws {
        app = try await Application.make(.testing)
        try await configure(app)
    }

    override func tearDown() async throws {
        try await app.asyncShutdown()
        app = nil
    }

    func test_GET_groupedByDay_returnsGroupedAppointments() async throws {
        try await app.test(.GET, "appointments/grouped-by-day") { res async throws in
            XCTAssertEqual(res.status, .ok)
            let groups = try res.content.decode([GroupedAppointmentsDTO].self)
            XCTAssertFalse(groups.isEmpty)

            // Cada grupo debe tener una clave YYYY-MM-DD válida y citas no vacías
            for group in groups {
                XCTAssertEqual(group.day.count, 10)
                XCTAssertFalse(group.appointments.isEmpty)
            }

            // Las claves deben venir ordenadas cronológicamente
            let days = groups.map(\.day)
            XCTAssertEqual(days, days.sorted())
        }
    }

    func test_GET_groupedByDay_filteredByStatus_returnsOnlyMatching() async throws {
        try await app.test(.GET, "appointments/grouped-by-day?status=confirmed") { res async throws in
            XCTAssertEqual(res.status, .ok)
            let groups = try res.content.decode([GroupedAppointmentsDTO].self)
            for group in groups {
                XCTAssertTrue(group.appointments.allSatisfy { $0.status == "confirmed" })
            }
        }
    }

    func test_groupingService_groupsRegularDaytimeAppointments() {
        // Citas a las 10:00, 12:00 y 17:00 hora Madrid del mismo día → todas en mismo grupo.
        let calendar = ClinicTimeZone.calendar
        let day = calendar.date(from: DateComponents(year: 2026, month: 7, day: 8))!
        let a = makeAppointment(at: day.addingTimeInterval(10 * 3600))
        let b = makeAppointment(at: day.addingTimeInterval(12 * 3600))
        let c = makeAppointment(at: day.addingTimeInterval(17 * 3600))

        let service = AppointmentGroupingService()
        let groups = service.groupedByDay([a, b, c])

        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(groups.first?.appointments.count, 3)
    }

    private func makeAppointment(at date: Date) -> Appointment {
        Appointment(
            patientName: "Test",
            dentistName: "Dra. Test",
            scheduledAt: date,
            status: .pending,
            reason: "Test"
        )
    }
}
