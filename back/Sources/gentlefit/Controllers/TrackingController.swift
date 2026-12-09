//
//  TrackingController.swift
//  gentlefit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Fluent
import JWT
import Vapor

struct TrackingController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let tracking = routes
            .grouped("tracking")
            .grouped(JWTMiddleware())

        tracking.post("weight", use: logWeight)
    }

    func logWeight(req: Request) async throws -> Response {
        let payload = try req.auth.require(UserPayload.self)
        guard let user = try await UserModel.find(payload.id, on: req.db) else {
            throw Abort(.notFound, reason: "User not found")
        }

        let input = try req.content.decode(CreateWeightEntryDTO.self)
        guard input.weight > 0 else {
            throw Abort(.badRequest, reason: "Weight must be positive")
        }

        let entry = WeightEntryModel(weight: input.weight, userID: try user.requireID())
        if let loggedAt = input.loggedAt {
            entry.createdAt = loggedAt
        }
        try await entry.save(on: req.db)

        return try await entry.toDTO().encodeResponse(status: .created, for: req)
    }
}
