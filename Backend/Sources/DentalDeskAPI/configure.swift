import Vapor

public struct AppContext {
    public let repository: AppointmentRepository
    public let service: AppointmentService

    public init(repository: AppointmentRepository, service: AppointmentService) {
        self.repository = repository
        self.service = service
    }
}

public struct AppContextStorageKey: StorageKey {
    public typealias Value = AppContext
}

public extension Application {
    var dentalDesk: AppContext {
        get {
            guard let context = self.storage[AppContextStorageKey.self] else {
                fatalError("DentalDesk AppContext no configurado. Llama a configure(_:) primero.")
            }
            return context
        }
        set {
            self.storage[AppContextStorageKey.self] = newValue
        }
    }
}

public func configure(_ app: Application) async throws {
    app.http.server.configuration.hostname = Environment.get("HOST") ?? "127.0.0.1"
    app.http.server.configuration.port = Int(Environment.get("PORT") ?? "8080") ?? 8080

    let encoder = ISO8601.makeJSONEncoder()
    let decoder = ISO8601.makeJSONDecoder()
    ContentConfiguration.global.use(encoder: encoder, for: .json)
    ContentConfiguration.global.use(decoder: decoder, for: .json)

    let seed = SeedDataLoader.appointments()
    let repository = InMemoryAppointmentRepository(seed: seed)
    let service = AppointmentService(repository: repository)

    app.dentalDesk = AppContext(repository: repository, service: service)

    try routes(app)
}
