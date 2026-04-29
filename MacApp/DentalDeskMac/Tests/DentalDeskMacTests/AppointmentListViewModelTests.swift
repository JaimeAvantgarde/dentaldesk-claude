import XCTest
import DentalDeskClient
@testable import DentalDeskMac

@MainActor
final class AppointmentListViewModelTests: XCTestCase {

    func test_load_populatesGroupsFromRepository() async {
        let repo = TestAppointmentRepository()
        repo.groupedSeed = [
            DayGroup(day: "2026-04-29", appointments: [stub("Marta", .confirmed)]),
            DayGroup(day: "2026-04-30", appointments: [stub("Ana", .pending)])
        ]
        let svc = AppointmentService(repository: repo)
        let vm = AppointmentListViewModel(service: svc)

        await vm.load()

        XCTAssertEqual(vm.groups.count, 2)
        if case .loaded = vm.loadState { } else {
            XCTFail("Esperaba estado loaded, fue \(vm.loadState)")
        }
    }

    func test_setFilter_pending_passesFilterToRepository() async {
        let repo = TestAppointmentRepository()
        repo.groupedSeed = [
            DayGroup(day: "2026-04-29", appointments: [
                stub("Marta", .confirmed),
                stub("Pedro", .pending)
            ])
        ]
        let vm = AppointmentListViewModel(service: AppointmentService(repository: repo))
        await vm.setFilter(.pending)
        XCTAssertEqual(repo.lastFilterUsed, .pending)
        XCTAssertEqual(vm.statusFilter, .pending)
    }

    func test_load_whenBackendFails_setsFailedState() async {
        let repo = TestAppointmentRepository()
        repo.behaviour = .offlineFailure
        let vm = AppointmentListViewModel(service: AppointmentService(repository: repo))

        await vm.load()

        if case .failed = vm.loadState { } else {
            XCTFail("Esperaba estado failed, fue \(vm.loadState)")
        }
        XCTAssertTrue(vm.groups.isEmpty)
    }

    func test_localGroupingFallback_usesGroupingService() async {
        let repo = TestAppointmentRepository()
        repo.seed = [
            stub("Marta", .confirmed, daysFromNow: 0),
            stub("Pedro", .pending, daysFromNow: 1)
        ]
        let madrid = Calendar(identifier: .gregorian).withTimeZone("Europe/Madrid")
        let groupingService = AppointmentGroupingService(calendar: madrid)
        let vm = AppointmentListViewModel(
            service: AppointmentService(repository: repo, grouping: groupingService),
            groupingService: groupingService,
            preferRemoteGrouping: false
        )

        await vm.load()

        XCTAssertEqual(vm.groups.count, 2)
    }

    func test_updateStatus_propagatesToRepository() async {
        let repo = TestAppointmentRepository()
        let target = stub("Marta", .pending)
        repo.seed = [target]
        repo.groupedSeed = [DayGroup(day: "2026-04-29", appointments: [target])]
        let vm = AppointmentListViewModel(service: AppointmentService(repository: repo))
        await vm.load()

        await vm.updateStatus(of: target.id, to: .confirmed)

        XCTAssertEqual(repo.statusUpdates.count, 1)
        XCTAssertEqual(repo.statusUpdates.first?.1, .confirmed)
    }

    // MARK: - Helpers

    private func stub(
        _ name: String,
        _ status: AppointmentStatus,
        daysFromNow: Int = 0
    ) -> Appointment {
        let madrid = Calendar(identifier: .gregorian).withTimeZone("Europe/Madrid")
        let date = madrid.date(byAdding: .day, value: daysFromNow, to: madrid.startOfDay(for: Date())) ?? Date()
        return Appointment(
            id: UUID(),
            patientName: name,
            dentistName: "Dra. Test",
            scheduledAt: date.addingTimeInterval(10 * 3600),
            status: status,
            reason: "Test",
            createdAt: date,
            updatedAt: date
        )
    }
}

private extension Calendar {
    func withTimeZone(_ identifier: String) -> Calendar {
        var c = self
        c.timeZone = TimeZone(identifier: identifier) ?? c.timeZone
        return c
    }
}
