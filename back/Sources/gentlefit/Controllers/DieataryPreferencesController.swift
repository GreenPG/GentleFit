//
//  DietaryPreferencesController.swift
//  gentlefit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Fluent
import Foundation
import JWT
import Vapor

struct DietaryPreferencesController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let dietaryPreferences = routes.grouped("dietaryPreferences").grouped(JWTMiddleware())
        dietaryPreferences.get(use: get)
    }

    func get(req: Request) async throws -> [DietaryPreferenceDTO] {
        return try await FoodPreferenceModel
            .query(on: req.db)
            .all()
            .map( { try $0.toDTO() } )
    }
}
