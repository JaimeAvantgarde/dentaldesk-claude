import XCTest
@testable import DentalDeskClient

final class AppointmentFilteringTests: XCTestCase {

    func test_filtersByPending() {
        let svc = AppointmentGroupingService()
        let appts = [
            stub("Alicia", .pending),
            stub("Bea", .confirmed),
            stub("Carlos", .pending)
        ]
        let pending = svc.filter(appts, byStatus: .pending)
        XCTAssertEqual(pending.map(\.patientName), ["Alicia", "Carlos"])
    }

    func test_returnsAllWhenStatusNil() {
        let svc = AppointmentGroupingService()
        let appts = [
            stub("Alicia", .pending),
            stub("Bea", .confirmed)
        ]
        XCTAssertEqual(svc.filter(appts, byStatus: nil).count, 2)
    }

    private func stub(_ name: String, _ status: AppointmentStatus) -> Appointment {
        Appointment(
            id: UUID(),
            patientName: name,
            dentistName: "Dra. Test",
            scheduledAt: Date(),
            status: status,
            reason: "Test",
            createdAt: Date(),
            updatedAt: Date()
        )
    }
}
