import XCTest
@testable import DentalDeskClient

final class AppointmentGroupingTests: XCTestCase {

    func test_groupsRegularDaytimeAppointmentsByDay() {
        let madrid = TimeZone(identifier: "Europe/Madrid")!
        let svc = AppointmentGroupingService(calendar: makeCalendar(timeZone: madrid))
        let day1 = makeDate(year: 2026, month: 7, day: 8, hour: 10, minute: 0, timeZone: madrid)
        let day1b = makeDate(year: 2026, month: 7, day: 8, hour: 12, minute: 30, timeZone: madrid)
        let day2 = makeDate(year: 2026, month: 7, day: 9, hour: 9, minute: 0, timeZone: madrid)

        let groups = svc.groupedByDay([
            stub(at: day1),
            stub(at: day1b),
            stub(at: day2)
        ])

        XCTAssertEqual(groups.map(\.day), ["2026-07-08", "2026-07-09"])
        XCTAssertEqual(groups.first?.appointments.count, 2)
    }

    func test_sortsAppointmentsWithinGroupChronologically() {
        let madrid = TimeZone(identifier: "Europe/Madrid")!
        let svc = AppointmentGroupingService(calendar: makeCalendar(timeZone: madrid))
        let later = makeDate(year: 2026, month: 7, day: 8, hour: 17, minute: 0, timeZone: madrid)
        let earlier = makeDate(year: 2026, month: 7, day: 8, hour: 9, minute: 0, timeZone: madrid)

        let groups = svc.groupedByDay([
            stub(at: later, name: "Tarde"),
            stub(at: earlier, name: "Mañana")
        ])

        XCTAssertEqual(groups.first?.appointments.first?.patientName, "Mañana")
        XCTAssertEqual(groups.first?.appointments.last?.patientName, "Tarde")
    }

    // MARK: - Helpers

    func makeCalendar(timeZone: TimeZone) -> Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone
        return cal
    }

    func makeDate(year: Int, month: Int, day: Int, hour: Int, minute: Int, timeZone: TimeZone) -> Date {
        var c = DateComponents()
        c.year = year; c.month = month; c.day = day
        c.hour = hour; c.minute = minute
        c.timeZone = timeZone
        return Calendar(identifier: .gregorian).date(from: c)!
    }

    func stub(at date: Date, name: String = "Test") -> Appointment {
        Appointment(
            id: UUID(),
            patientName: name,
            dentistName: "Dra. Test",
            scheduledAt: date,
            status: .pending,
            reason: "Test",
            createdAt: date,
            updatedAt: date
        )
    }
}
