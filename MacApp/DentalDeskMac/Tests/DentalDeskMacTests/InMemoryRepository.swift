import Foundation
import DentalDeskClient

/// Repositorio in-memory para tests del ViewModel: permite simular respuestas
/// sin levantar el backend.
final class TestAppointmentRepository: AppointmentRepository, @unchecked Sendable {
    enum Behaviour: Sendable {
        case success
        case failure(String)
        case offlineFailure
    }

    var behaviour: Behaviour = .success
    var seed: [Appointment] = []
    var groupedSeed: [DayGroup] = []
    var lastFilterUsed: AppointmentStatus? = nil
    var statusUpdates: [(UUID, AppointmentStatus)] = []

    func fetchAll(filterStatus: AppointmentStatus?) async throws -> [Appointment] {
        try maybeThrow()
        lastFilterUsed = filterStatus
        guard let status = filterStatus else { return seed }
        return seed.filter { $0.status == status }
    }

    func fetchGroupedByDay(filterStatus: AppointmentStatus?) async throws -> [DayGroup] {
        try maybeThrow()
        lastFilterUsed = filterStatus
        if let status = filterStatus {
            return groupedSeed.map { group in
                DayGroup(
                    day: group.day,
                    appointments: group.appointments.filter { $0.status == status }
                )
            }
        }
        return groupedSeed
    }

    func create(patientName: String, dentistName: String, scheduledAt: Date, reason: String) async throws -> Appointment {
        try maybeThrow()
        let new = Appointment(
            id: UUID(),
            patientName: patientName,
            dentistName: dentistName,
            scheduledAt: scheduledAt,
            status: .pending,
            reason: reason,
            createdAt: Date(),
            updatedAt: Date()
        )
        seed.append(new)
        return new
    }

    func updateStatus(id: UUID, status: AppointmentStatus) async throws -> Appointment {
        try maybeThrow()
        statusUpdates.append((id, status))
        guard let index = seed.firstIndex(where: { $0.id == id }) else {
            throw APIError.server(statusCode: 404, message: "Cita no encontrada")
        }
        let original = seed[index]
        let updated = Appointment(
            id: original.id,
            patientName: original.patientName,
            dentistName: original.dentistName,
            scheduledAt: original.scheduledAt,
            status: status,
            reason: original.reason,
            createdAt: original.createdAt,
            updatedAt: Date()
        )
        seed[index] = updated
        return updated
    }

    private func maybeThrow() throws {
        switch behaviour {
        case .success: return
        case .failure(let m): throw APIError.server(statusCode: 500, message: m)
        case .offlineFailure: throw APIError.transport("Backend no responde")
        }
    }
}
