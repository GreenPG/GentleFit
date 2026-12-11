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
    @Test("POST /meals creates a meal and calculates nutritional totals")
    func createMealSuccess() async throws {
        try await withApp { app in
            let (user, token) = try await registerAndLogin(app)
            let (chicken, broccoli) = try await seedFoods(app)

            let chickenID = try chicken.requireID()
            let broccoliID = try broccoli.requireID()
            let mealDate = try #require(ISO8601DateFormatter().date(from: "2026-11-30T12:30:00Z"))

            let requestBody = CreateMealDTO(
                mealType: .lunch,
                mealDate: mealDate,
                foods: [
                    // 200g chicken -> 330 kcal, 62g P, 0g C, 6g F
                    CreateMealFoodDTO(foodId: chickenID, quantity: 200, unit: .grams),
                    // 150g broccoli  -> 51 kcal, 4g P, 10g C, 0g F
                    CreateMealFoodDTO(foodId: broccoliID, quantity: 150, unit: .grams)
                ]
            )

            try await app.testing().test(
                .POST,
                "meals",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(requestBody)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .created)

                    let createdMeal = try res.content.decode(MealDTO.self)
                    #expect(createdMeal.userId == (user.id))
                    #expect(createdMeal.mealType == .lunch)
                    #expect(createdMeal.foods.count == 2)

                    #expect(createdMeal.totalCalories == 381) // 330 + 51
                    #expect(createdMeal.totalProteins == 66)  // 62 + 4
                    #expect(createdMeal.totalCarbs == 10)     // 0 + 10
                    #expect(createdMeal.totalFats == 6)       // 6 + 0

                    let chickenItem = try #require(createdMeal.foods.first { $0.foodID == chickenID })
                    #expect(chickenItem.foodName == "Chicken")
                    #expect(chickenItem.quantity == 200)
                    #expect(chickenItem.unit == .grams)
                    #expect(chickenItem.calculatedCalories == 330)

                    let broccoliItem = try #require(createdMeal.foods.first { $0.foodID == broccoliID })
                    #expect(broccoliItem.unit == .grams)
                    #expect(broccoliItem.calculatedCalories == 51)
                })
        }
    }

    @Test("POST /meals returns 401 when missing bearer token")
    func createMealUnauthorizedWithoutToken() async throws {
        try await withApp { app in
            let (chicken, _) = try await seedFoods(app)

            let requestBody = CreateMealDTO(
                mealType: .breakfast,
                mealDate: nil,
                foods: [
                    CreateMealFoodDTO(foodId: try chicken.requireID(), quantity: 100, unit: .grams)
                ]
            )

            try await app.testing().test(
                .POST,
                "meals",
                beforeRequest: { req in
                    try req.content.encode(requestBody)
                },
                afterResponse: { res in
                    #expect(res.status == .unauthorized)
                })
        }
    }

    @Test("POST /meals returns 400 when foods array is empty")
    func createMealFailsWhenFoodsArrayIsEmpty() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            let requestBody = CreateMealDTO(
                mealType: .snack,
                mealDate: nil,
                foods: []
            )

            try await app.testing().test(
                .POST,
                "meals",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                try req.content.encode(requestBody)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                    let mealCount = try await MealModel.query(on: app.db).count()
                    #expect(mealCount == 0)
                })
        }
    }

    @Test("POST /meals returns 400 when quantity is less than 1")
    func createMealFailsWhenQuantityIsInvalid() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)
            let (chicken, _) = try await seedFoods(app)

            let requestBody = CreateMealDTO(
                mealType: .dinner,
                mealDate: nil,
                foods: [
                    CreateMealFoodDTO(foodId: try chicken.requireID(), quantity: -5, unit: .grams)
                ]
            )

            try await app.testing().test(
                .POST,
                "meals",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(requestBody)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                })
        }
    }

    @Test("POST /meals returns 404 and rolls back when foodId does not exist")
    func createMealFailsWhenFoodDoesNotExist() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            let requestBody = CreateMealDTO(
                mealType: .lunch,
                mealDate: nil,
                foods: [
                    CreateMealFoodDTO(foodId: UUID(), quantity: 100, unit: .grams)
                ]
            )

            try await app.testing().test(
                .POST,
                "meals",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(requestBody)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .notFound)
                })
        }
    }

    @Test("POST /meals returns 400 for an invalid mealType enum value")
    func createMealFailsWithInvalidMealType() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)
            let (chicken, _) = try await seedFoods(app)

            let rawJSON = """
                {
                    "mealType": "brunch",
                    "foods": [
                        { "foodId": "\(try chicken.requireID())", "quantity": 100 }
                    ]
                }
                """

            try await app.testing().test(.POST, "meals", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
                req.headers.contentType = .json
                req.body = ByteBuffer(string: rawJSON)
            }, afterResponse: { res in
                #expect(res.status == .badRequest)
            })
        }
    }
}
