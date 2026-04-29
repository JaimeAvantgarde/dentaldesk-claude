import Vapor

public struct AppointmentsController: RouteCollection {
    let service: AppointmentService
    let mapper: AppointmentMapper

    public init(service: AppointmentService, mapper: AppointmentMapper = AppointmentMapper()) {
        self.service = service
        self.mapper = mapper
    }

    public func boot(routes: RoutesBuilder) throws {
        let appts = routes.grouped("appointments")
        appts.get(use: list)
        appts.get("grouped-by-day", use: groupedByDay)
        appts.get(":id", use: get)
        appts.post(use: create)
        appts.patch(":id", "status", use: updateStatus)
    }

    func list(req: Request) async throws -> [AppointmentDTO] {
        let status = try parseStatusQuery(req: req)
        let domain = try await service.list(filterStatus: status)
        return domain.map(mapper.toDTO)
    }

    func get(req: Request) async throws -> AppointmentDTO {
        let id = try parseID(req: req)
        do {
            let appt = try await service.get(id: id)
            return mapper.toDTO(appt)
        } catch AppointmentServiceError.notFound {
            throw Abort(.notFound, reason: "Cita \(id) no encontrada")
        }
    }

    func create(req: Request) async throws -> Response {
        try CreateAppointmentRequestDTO.validate(content: req)
        let body = try req.content.decode(CreateAppointmentRequestDTO.self)
        do {
            let created = try await service.create(body)
            let response = Response(status: .created)
            try response.content.encode(mapper.toDTO(created))
            return response
        } catch AppointmentMapperError.invalidScheduledAt(let raw) {
            throw Abort(.badRequest, reason: "scheduledAt no es ISO-8601 válido: \(raw)")
        } catch AppointmentMapperError.invalidStatus(let raw) {
            throw Abort(.badRequest, reason: "status inválido: \(raw)")
        }
    }

    func updateStatus(req: Request) async throws -> AppointmentDTO {
        let id = try parseID(req: req)
        try UpdateStatusRequestDTO.validate(content: req)
        let body = try req.content.decode(UpdateStatusRequestDTO.self)
        do {
            let updated = try await service.updateStatus(id: id, rawStatus: body.status)
            return mapper.toDTO(updated)
        } catch AppointmentServiceError.notFound {
            throw Abort(.notFound, reason: "Cita \(id) no encontrada")
        } catch AppointmentMapperError.invalidStatus(let raw) {
            throw Abort(.badRequest, reason: "status inválido: \(raw)")
        }
    }

    func groupedByDay(req: Request) async throws -> [GroupedAppointmentsDTO] {
        let status = try parseStatusQuery(req: req)
        let groups = try await service.groupedByDay(filterStatus: status)
        return groups.map { group in
            GroupedAppointmentsDTO(
                day: group.day,
                appointments: group.appointments.map(mapper.toDTO)
            )
        }
    }

    // MARK: - Helpers

    private func parseID(req: Request) throws -> UUID {
        guard let raw = req.parameters.get("id"),
              let id = UUID(uuidString: raw) else {
            throw Abort(.badRequest, reason: "id no es un UUID válido")
        }
        return id
    }

    private func parseStatusQuery(req: Request) throws -> AppointmentStatus? {
        guard let raw = try? req.query.get(String.self, at: "status") else {
            return nil
        }
        guard let status = AppointmentStatus(rawValue: raw) else {
            throw Abort(.badRequest, reason: "status inválido: \(raw)")
        }
        return status
    }
}
