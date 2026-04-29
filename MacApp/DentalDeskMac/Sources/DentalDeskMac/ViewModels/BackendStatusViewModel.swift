import Foundation
import Combine
import DentalDeskClient

@MainActor
public final class BackendStatusViewModel: ObservableObject {
    public enum Status: Equatable {
        case unknown
        case online
        case offline
    }

    @Published public private(set) var status: Status = .unknown
    @Published public private(set) var lastChecked: Date? = nil

    private let remote: AppointmentRemoteDataSource

    public init(remote: AppointmentRemoteDataSource) {
        self.remote = remote
    }

    public func refresh() async {
        let isOnline = await remote.ping()
        status = isOnline ? .online : .offline
        lastChecked = Date()
    }
}
