//
//  HealthGoalsController.swift
//  gentlefit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Fluent
import Foundation
import JWT
import Vapor

struct HealthGoalsController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let healthGoals = routes.grouped("healthGoals").grouped(JWTMiddleware())
        healthGoals.get(use: get)
    }

    func get(req: Request) async throws -> [HealthGoalDTO] {
        return try await HealthObjectiveModel
            .query(on: req.db)
            .all()
            .map( { try $0.toDTO() } )
    }
}
