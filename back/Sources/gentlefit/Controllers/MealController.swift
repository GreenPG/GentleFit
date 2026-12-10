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
}

