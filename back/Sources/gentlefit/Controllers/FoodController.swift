//
//  FoodController.swift
//  gentlefit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Fluent
import Vapor

struct FoodController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let foods = routes.grouped("foods").grouped(JWTMiddleware())
        foods.get(use: getFoods)
    }

    func getFoods(req: Request) async throws -> [FoodDTO] {

        let foods = try await FoodModel.query(on: req.db)
            .sort(\.$name, .ascending)
            .all()

        return try foods.map { try $0.toDTO() }
    }
}
