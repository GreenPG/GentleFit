//
//  DietaryPreferencesControllerTests.swift
//  gentlefit
//
//  Created by Apprenant76 on 07/12/2026.
//

@testable import gentlefit
import Fluent
import Foundation
import Testing
import VaporTesting

@Suite("DietaryPreferencesController tests", .serialized)
struct DietaryPreferencesControllerTests {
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

    @Test("GET /dietaryPreferences returns OK")
    func testGerDietaryPreferencesReturnsOK() async throws {
        try await withApp { app in
            let preferences = try await registerDietaryPreferences(app)
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .GET,
                "dietaryPreferences",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let data = try res.content.decode([FoodPreferenceModel].self)
                    #expect(data.count == 2)
                    #expect(data[0].id == preferences[0].id)
                    #expect(data[0].name == preferences[0].name)
                }
            )
        }
    }

    @Test("GET /healthGoals without token returns Unauthorized")
    func testGetHealthGoalsWithoutTokenRetursnUnauthorized() async throws {
        try await withApp { app in
            try await app.testing().test(
                .GET,
                "healthGoals",
                afterResponse: { res async throws in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }
}
