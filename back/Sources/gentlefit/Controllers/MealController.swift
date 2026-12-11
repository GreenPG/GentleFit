//
//  MealController.swift
//  gentlefit
//
//  Created by Apprenant76 on 09/12/2026.
//

import Fluent
import Vapor
import JWT

struct MealController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let meals = routes.grouped("meals").grouped(JWTMiddleware())

        meals.get(use: getMeals)
        meals.post(use: createMeal)
    }

    func getMeals(req: Request) async throws -> [MealDTO] {
        let payload = try req.auth.require(UserPayload.self)

        let queryParams = try req.query.decode(MealQueryDTO.self)

        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate]
        dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)

        var query = MealModel.query(on: req.db)
            .filter(\.$user.$id == payload.id)
            .with(\.$mealFoods) { mealFood in
                mealFood.with(\.$food)
                mealFood.with(\.$meal)
            }
            .with(\.$user)

        guard let dateString = queryParams.date else {
            throw Abort(.badRequest, reason: "Missing expected date in the query")
        }
        guard let startOfDay = dateFormatter.date(from: dateString),
              let endOfDay = Calendar(identifier: .gregorian).date(byAdding: .day, value: 1, to: startOfDay) else {
            throw Abort(.badRequest, reason: "Invalid 'date' format. Expected YYYY-MM-DD.")
        }
        query = query
            .filter(\.$date >= startOfDay)
            .filter(\.$date < endOfDay)


        let res = try await query.all()
        return try res.map( { try $0.toDTO() })
    }

    func createMeal(req: Request) async throws -> Response {
        let payload = try req.auth.require(UserPayload.self)

        try CreateMealDTO.validate(content: req)
        let newMeal = try req.content.decode(CreateMealDTO.self)

        guard !newMeal.foods.isEmpty else {
            throw Abort(.badRequest, reason: "A meal must contain at least one food item.")
        }

        let requestedFoodIDs = newMeal.foods.map(\.foodId)
        let existingFoodsCount = try await FoodModel.query(on: req.db)
            .filter(\.$id ~~ requestedFoodIDs)
            .count()

        guard existingFoodsCount == requestedFoodIDs.count else {
            throw Abort(.notFound, reason: "One or more food items could not be found.")
        }

        let meal = MealModel(
            type: newMeal.mealType.rawValue,
            date: newMeal.mealDate ?? Date(),
            userID: payload.id
        )
        try await meal.save(on: req.db)
        let mealID = try meal.requireID()

        let pivotModels = newMeal.foods.map { item in
            MealFoodModel(
                mealID: mealID,
                foodID: item.foodId,
                quantity: item.quantity,
                quantityType: (item.unit ?? .grams).rawValue
            )
        }
        try await pivotModels.create(on: req.db)

        guard let savedMeal = try await MealModel.query(on: req.db)
            .filter(\.$id == mealID)
            .with(\.$user)
            .with(\.$mealFoods, { mealFood in
                mealFood.with(\.$food)
            })
            .first()
        else {
            throw Abort(.internalServerError, reason: "Failed to load created meal.")
        }

        return try await savedMeal.toDTO().encodeResponse(status: .created, for: req)
    }
}

