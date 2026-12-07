//
//  HealthGoalControllerTests.swift
//  gentlefit
//
//  Created by Apprenant76 on 07/12/2026.
//

@testable import gentlefit
import Fluent
import Foundation
import Testing
import VaporTesting

@Suite("HealthGoalController tests", .serialized)
struct HealthGoalControllerTests {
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

    @Test("GET /healthGoals returns OK")
    func testGetHealthGoalsReturnsOK() async throws {
        try await withApp { app in
            let goals = try await registerHealthGoals(app)
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .GET,
                "healthGoals",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let data = try res.content.decode([HealthGoalDTO].self)
                    #expect(data.count == 2)
                    #expect(data[0].id == goals[0].id)
                    #expect(data[0].name == goals[0].name)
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
