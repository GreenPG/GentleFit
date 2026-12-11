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
}
