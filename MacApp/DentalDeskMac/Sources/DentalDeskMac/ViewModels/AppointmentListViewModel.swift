import Foundation
import Combine
import DentalDeskClient

@MainActor
public final class AppointmentListViewModel: ObservableObject {
    public enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    @Published public private(set) var groups: [DayGroup] = []
    @Published public private(set) var loadState: LoadState = .idle
    @Published public var statusFilter: AppointmentStatus? = nil

    private let service: AppointmentService
    private let groupingService: AppointmentGroupingService

    /// Si es true, la lista por días se obtiene del endpoint backend
    /// `/appointments/grouped-by-day`. Si es false, se hace localmente.
    public var preferRemoteGrouping: Bool

    public init(
        service: AppointmentService,
        groupingService: AppointmentGroupingService = AppointmentGroupingService(),
        preferRemoteGrouping: Bool = true
    ) {
        self.service = service
        self.groupingService = groupingService
        self.preferRemoteGrouping = preferRemoteGrouping
    }

    public func load() async {
        loadState = .loading
        do {
            if preferRemoteGrouping {
                groups = try await service.loadGroupedByDay(filterStatus: statusFilter)
            } else {
                let appts = try await service.loadAppointments(filterStatus: statusFilter)
                groups = groupingService.groupedByDay(appts)
            }
            loadState = .loaded
        } catch {
            loadState = .failed(error.localizedDescription)
            groups = []
        }
    }

    public func setFilter(_ status: AppointmentStatus?) async {
        statusFilter = status
        await load()
    }

    public func updateStatus(of appointmentId: UUID, to newStatus: AppointmentStatus) async {
        do {
            _ = try await service.updateStatus(id: appointmentId, status: newStatus)
            await load()
        } catch {
            loadState = .failed(error.localizedDescription)
        }
    }
}
