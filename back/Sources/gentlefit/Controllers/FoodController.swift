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
        foods.post(use: createFood)
    }

    func getFoods(req: Request) async throws -> [FoodDTO] {

        let foods = try await FoodModel.query(on: req.db)
            .sort(\.$name, .ascending)
            .all()

        return try foods.map { try $0.toDTO() }
    }

    func createFood(req: Request) async throws -> Response {
        try CreateFoodDTO.validate(content: req)
        let newFood = try req.content.decode(CreateFoodDTO.self)

        let trimmedName = newFood.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            throw Abort(.badRequest, reason: "Food name cannot be empty or whitespace.")
        }

        let food = FoodModel(
            name: trimmedName,
            caloriesPer100g: newFood.caloriesPer100g,
            proteinsPer100g: newFood.proteinsPer100g,
            glucidsPer100g: newFood.carbsPer100g,
            fatsPer100g: newFood.fatsPer100g
        )
        try await food.save(on: req.db)

        return try await food.toDTO().encodeResponse(status: .created, for: req)
    }
}
