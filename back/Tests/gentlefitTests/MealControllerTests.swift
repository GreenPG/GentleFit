//
//  MealRouteTests.swift
//  gentlefit
//
//  Created by Apprenant76 on 10/12/2026.
//

@testable import gentlefit
import Fluent
import Foundation
import Testing
import VaporTesting

@Suite("GET /meals Route Tests", .serialized)
struct MealRouteTests {

    private func withApp(_ test: (Application) async throws -> Void) async throws {
        setenv("JWT_KEY", "test-secret-key", 1)
        let app = try await Application.make(.testing)
        do {
            try await configure(app)
            try await app.autoMigrate()
            try await test(app)
            try await app.autoRevert()
        } catch {
            try? await app.autoRevert()
            try await app.asyncShutdown()
            throw error
        }
        try await app.asyncShutdown()
    }

    @Test("Returns 401 Unauthorized when Bearer token is missing")
    func getMealsUnauthorized() async throws {
        try await withApp { app in
            try await app.testing().test(.GET, "meals") { res async in
                #expect(res.status == .unauthorized)
            }
        }
    }

    @Test("Returns empty array when user has no logged meals")
    func getMealsEmpty() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app
                .testing()
                .test(.GET, "meals?date=\(Date().ISO8601Format())", beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                }) { res async throws in
                    #expect(res.status == .ok)
                    let meals = try res.content.decode([MealDTO].self)
                    #expect(meals.isEmpty)
                }
        }
    }

    @Test("Returns user meals with accurate macro calculations (grams & units) and isolates other users")
    func getMealsSuccessAndMacroCalculation() async throws {
        try await withApp { app in
            let (camille, camilleToken) = try await registerAndLogin(app)
            let (bob, _) = try await registerAndLogin(app, email: "bob@example.com")

            let potatoe = try await registerFood(app)
            let chicken = try await registerFood(
                app,
                caloriesPer100g: 100,
                proteinsPer100g: 100,
                carbsPer100g: 100,
                fatsPer100g: 100
            )

            let camilleMeal = try await registerMeal(
                app,
                userID: camille.id!,
                mealType: .breakfast,
                foods: [potatoe, chicken]
            )

            let _ = try await registerMeal(
                app,
                userID: bob.id!,
                mealType: .dinner,
                foods: [chicken]
            )

            try await app.testing().test(
                .GET,
                "meals?date=\(Date().ISO8601Format())",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: camilleToken)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let meals = try res.content.decode([MealDTO].self)
                    #expect(meals.count == 1)

                    let meal = meals[0]
                    #expect(meal.id == camilleMeal.id)
                    #expect(meal.userId == camille.id)
                    #expect(meal.mealType == .breakfast)
                    #expect(meal.foods.count == 2)

                    #expect(meal.totalCalories == 200)
                    #expect(meal.totalProteins == 200)
                    #expect(meal.totalCarbs == 200)
                    #expect(meal.totalFats == 200)
                }
            )
        }
    }


    @Test("Returns 400 Bad Request for malformed query parameters")
    func getMealsInvalidQueryParameters() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)
            let invalidPaths = [
                "meals?date=30-11-2026",
            ]

            for path in invalidPaths {
                try await app.testing().test(.GET, path, beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                }) { res async in
                    #expect(res.status == .badRequest)
                }
            }
        }
    }
}
