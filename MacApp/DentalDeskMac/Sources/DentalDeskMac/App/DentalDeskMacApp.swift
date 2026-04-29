import SwiftUI
import DentalDeskClient

@main
struct DentalDeskMacApp: App {
    private let environment = AppEnvironment.live()

    var body: some Scene {
        WindowGroup("DentalDesk") {
            DashboardScreen(environment: environment)
                .frame(minWidth: 980, minHeight: 640)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unifiedCompact)
    }
}

/// Wiring de las dependencias de la app.
struct AppEnvironment {
    let api: APIClient
    let repository: AppointmentRepository
    let service: AppointmentService
    let remote: AppointmentRemoteDataSource
    let groupingService: AppointmentGroupingService

    static func live() -> AppEnvironment {
        let port = ProcessInfo.processInfo.environment["DENTALDESK_PORT"] ?? "8080"
        let api = APIClient(baseURL: URL(string: "http://127.0.0.1:\(port)")!)
        let remote = AppointmentRemoteDataSource(api: api)
        let repository = AppointmentRepositoryImpl(remote: remote)
        let grouping = AppointmentGroupingService()
        let service = AppointmentService(repository: repository, grouping: grouping)
        return AppEnvironment(
            api: api,
            repository: repository,
            service: service,
            remote: remote,
            groupingService: grouping
        )
    }
}
