import Foundation

public actor InMemoryAppointmentRepository: AppointmentRepository {
    private var storage: [UUID: Appointment] = [:]

    public init(seed: [Appointment] = []) {
        for appt in seed {
            storage[appt.id] = appt
        }
    }

    public func all() async throws -> [Appointment] {
        storage.values.sorted { $0.scheduledAt < $1.scheduledAt }
    }

    public func filter(byStatus status: AppointmentStatus) async throws -> [Appointment] {
        storage.values
            .filter { $0.status == status }
            .sorted { $0.scheduledAt < $1.scheduledAt }
    }

    public func find(id: UUID) async throws -> Appointment? {
        storage[id]
    }

    public func create(_ appointment: Appointment) async throws -> Appointment {
        storage[appointment.id] = appointment
        return appointment
    }

    public func updateStatus(id: UUID, status: AppointmentStatus, now: Date) async throws -> Appointment? {
        guard var existing = storage[id] else { return nil }
        existing.status = status
        existing.updatedAt = now
        storage[id] = existing
        return existing
    }
}
