//
//  FoodTests.swift
//  gentlefit
//
//  Created by Apprenant76 on 11/12/2026.
//

@testable import gentlefit
import Fluent
import Foundation
import Testing
import VaporTesting

@Suite("Foods API Tests", .serialized)
struct FoodTests {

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

    @Test("GET /foods returns all foods sorted alphabetically")
    func getFoodsReturnsAll() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)
            let _ = try await seedFoods(app)

            try await app.testing().test(.GET, "foods", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
            }, afterResponse: { res in
                #expect(res.status == .ok)

                let foods = try res.content.decode([FoodDTO].self)
                #expect(foods.count == 2)
                #expect(foods.map(\.name) == ["Broccoli", "Chicken"])

                let broccoli = try #require(foods.first)
                #expect(broccoli.caloriesPer100g == 34)
                #expect(broccoli.proteinsPer100g == 3)
                #expect(broccoli.carbsPer100g == 7)
                #expect(broccoli.fatsPer100g == 0)
            })
        }
    }

    @Test("GET /foods returns 401 without bearer token")
    func getFoodsUnauthorized() async throws {
        try await withApp { app in
            try await app.testing().test(.GET, "foods", afterResponse: { res in
                #expect(res.status == .unauthorized)
            })
        }
    }

    @Test("POST /foods creates a custom food item and returns 201")
    func createFoodSuccess() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            let requestBody = CreateFoodDTO(
                name: "Greek Yogurt",
                caloriesPer100g: 59,
                proteinsPer100g: 10,
                carbsPer100g: 4,
                fatsPer100g: 0
            )

            try await app.testing().test(
                .POST,
                "foods",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(requestBody)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .created)

                    let createdFood = try res.content.decode(FoodDTO.self)
                    #expect(createdFood.name == "Greek Yogurt")
                    #expect(createdFood.caloriesPer100g == 59)
                    #expect(createdFood.proteinsPer100g == 10)
                    #expect(createdFood.carbsPer100g == 4)
                    #expect(createdFood.fatsPer100g == 0)

                    let savedCount = try await FoodModel.query(on: app.db).count()
                    #expect(savedCount == 1)
                })
        }
    }

    @Test("POST /foods returns 401 without bearer token")
    func createFoodUnauthorized() async throws {
        try await withApp { app in
            let requestBody = CreateFoodDTO(
                name: "Oats",
                caloriesPer100g: 389,
                proteinsPer100g: 17,
                carbsPer100g: 66,
                fatsPer100g: 7
            )

            try await app.testing().test(
                .POST,
                "foods",
                beforeRequest: { req in
                    try req.content.encode(requestBody)
                },
                afterResponse: { res in
                    #expect(res.status == .unauthorized)
                })
        }
    }

    @Test("POST /foods returns 400 when name is empty or whitespace")
    func createFoodFailsWithEmptyName() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            let requestBody = CreateFoodDTO(
                name: "   ",
                caloriesPer100g: 100,
                proteinsPer100g: 10,
                carbsPer100g: 10,
                fatsPer100g: 2
            )

            try await app.testing().test(
                .POST,
                "foods",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(requestBody)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                    let count = try await FoodModel.query(on: app.db).count()
                    #expect(count == 0)
                })
        }
    }

    @Test("POST /foods returns 400 when nutritional values are negative")
    func createFoodFailsWithNegativeMacros() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            let requestBody = CreateFoodDTO(
                name: "Invalid Food",
                caloriesPer100g: -50,
                proteinsPer100g: 10,
                carbsPer100g: 10,
                fatsPer100g: 2
            )

            try await app.testing().test(.POST, "foods", beforeRequest: { req in
                req.headers.bearerAuthorization = BearerAuthorization(token: token)
                try req.content.encode(requestBody)
            }, afterResponse: { res async throws in
                #expect(res.status == .badRequest)
                let count = try await FoodModel.query(on: app.db).count()
                #expect(count == 0)
            })
        }
    }
}
