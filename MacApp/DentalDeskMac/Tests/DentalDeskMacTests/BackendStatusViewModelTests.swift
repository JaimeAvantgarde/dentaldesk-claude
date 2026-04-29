import XCTest
import DentalDeskClient
@testable import DentalDeskMac

@MainActor
final class BackendStatusViewModelTests: XCTestCase {

    func test_refresh_setsOnline_whenPingSucceeds() async {
        let session = StubSession(statusCode: 200)
        let api = APIClient(baseURL: URL(string: "http://127.0.0.1:8080")!, session: session)
        let remote = AppointmentRemoteDataSource(api: api)
        let vm = BackendStatusViewModel(remote: remote)

        await vm.refresh()

        XCTAssertEqual(vm.status, .online)
        XCTAssertNotNil(vm.lastChecked)
    }

    func test_refresh_setsOffline_whenPingFails() async {
        let session = StubSession(error: URLError(.cannotConnectToHost))
        let api = APIClient(baseURL: URL(string: "http://127.0.0.1:8080")!, session: session)
        let remote = AppointmentRemoteDataSource(api: api)
        let vm = BackendStatusViewModel(remote: remote)

        await vm.refresh()

        XCTAssertEqual(vm.status, .offline)
    }
}

final class StubSession: HTTPRequestPerforming, @unchecked Sendable {
    var statusCode: Int = 200
    var error: Error? = nil
    var data: Data = Data()

    init(statusCode: Int = 200, error: Error? = nil, data: Data = Data()) {
        self.statusCode = statusCode
        self.error = error
        self.data = data
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        if let error = error { throw error }
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
        return (data, response)
    }
}
