import XCTest
import DentalDeskClient
@testable import DentalDeskMac

/// Replica el caso de medianoche desde la perspectiva del ViewModel de la app.
///
/// Este test FALLA mientras el bug de timezone esté presente. Documenta el
/// contrato esperado del ViewModel:
///
/// > Una cita programada a las 00:30 hora Europe/Madrid del 15 de mayo debe
/// > aparecer en el grupo del día 2026-05-15 cuando el ViewModel utiliza
/// > agrupación local (preferRemoteGrouping = false).
@MainActor
final class MidnightTimezoneViewModelTests: XCTestCase {

    func test_localGrouping_assignsMidnightAppointmentToMadridDay() async {
        // 00:30 Madrid del 15 mayo 2026 → 22:30 UTC del 14 mayo
        let scheduled = ISO8601DateFormatter().date(from: "2026-05-14T22:30:00Z")!

        let appointment = Appointment(
            id: UUID(),
            patientName: "Madrugada Paciente",
            dentistName: "Dra. García",
            scheduledAt: scheduled,
            status: .confirmed,
            reason: "Urgencia nocturna",
            createdAt: Date(),
            updatedAt: Date()
        )

        let repo = TestAppointmentRepository()
        repo.seed = [appointment]

        // Simulamos un Mac de la recepción cuya zona horaria del sistema NO
        // está bien configurada (cualquier cosa que no sea Europe/Madrid).
        // El ViewModel DEBE seguir agrupando por la zona horaria de la
        // clínica, no por la del sistema.
        var fakeSystemCalendar = Calendar(identifier: .gregorian)
        fakeSystemCalendar.timeZone = TimeZone(identifier: "America/New_York")!
        let groupingService = AppointmentGroupingService(calendar: fakeSystemCalendar)
        let service = AppointmentService(repository: repo, grouping: groupingService)
        let vm = AppointmentListViewModel(
            service: service,
            groupingService: groupingService,
            preferRemoteGrouping: false
        )

        await vm.load()

        XCTAssertEqual(vm.groups.count, 1)
        XCTAssertEqual(
            vm.groups.first?.day,
            "2026-05-15",
            """
            La cita debe agruparse en el día 2026-05-15 (Europe/Madrid). \
            Si aparece como '2026-05-14' u otro, el ViewModel está usando \
            la zona horaria del sistema en lugar de la zona horaria de la \
            clínica. Revisa AppointmentGroupingService y la inyección de \
            dependencias en DentalDeskMacApp.
            """
        )
    }
}
