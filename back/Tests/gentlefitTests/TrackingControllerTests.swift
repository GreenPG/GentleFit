//
//  TrackingControllerTests.swift
//  gentlefit
//
//  Created by Apprenant76 on 07/12/2026.
//

@testable import gentlefit
import Fluent
import Foundation
import JWT
import Testing
import VaporTesting

@Suite("TrackingController tests", .serialized)
struct TrackingControllerTests {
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

    private func registerAndLogin(
        _ app: Application,
        email: String = "camille@example.com"
    ) async throws -> (user: UserDTO, token: String) {
        _ = try await registerUser(app, email: email)
        var auth: AuthDTO?
        try await app.testing().test(
            .POST,
            "/auth/login",
            beforeRequest: { req in
                try req.content.encode(LoginDTO(email: email, password: "password"))
            },
            afterResponse: { res async throws in
                auth = try res.content.decode(AuthDTO.self)
            }
        )
        guard let auth else {
            throw Abort(.internalServerError)
        }
        return (auth.user, auth.token)
    }

    @Test("POST /tracking/weight without token returns unauthorized")
    func logWeightWithoutTokenReturnsUnauthorized() async throws {
        try await withApp { app in
            try await app.testing().test(
                .POST,
                "/tracking/weight",
                beforeRequest: { req in
                    try req.content.encode(CreateWeightEntryDTO(weight: 61.4, loggedAt: nil))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }

    @Test("POST /tracking/weight with invalid token returns unauthorized")
    func logWeightWithInvalidTokenReturnsUnauthorized() async throws {
        try await withApp { app in
            try await app.testing().test(
                .POST,
                "/tracking/weight",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: "invalid.jwt.token")
                    try req.content.encode(CreateWeightEntryDTO(weight: 61.4, loggedAt: nil))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }

    @Test("POST /tracking/weight when user does not exist returns not found")
    func logWeightWhenUserNotFoundReturnsNotFound() async throws {
        try await withApp { app in
            let signer = JWTSigner.hs256(key: "test-secret-key")
            let token = try signer.sign(UserPayload(id: UUID()))

            try await app.testing().test(
                .POST,
                "/tracking/weight",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(CreateWeightEntryDTO(weight: 61.4, loggedAt: nil))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .notFound)
                }
            )
        }
    }

    @Test("POST /tracking/weight with non-positive weight returns bad request")
    func logWeightWithNonPositiveWeightReturnsBadRequest() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .POST,
                "/tracking/weight",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(CreateWeightEntryDTO(weight: 0, loggedAt: nil))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("POST /tracking/weight logs weight without loggedAt and returns created")
    func logWeightWithoutLoggedAtReturnsCreated() async throws {
        try await withApp { app in
            let (user, token) = try await registerAndLogin(app)
            let userID = try #require(user.id)

            try await app.testing().test(
                .POST,
                "/tracking/weight",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(CreateWeightEntryDTO(weight: 61.4, loggedAt: nil))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .created)
                    let entry = try res.content.decode(WeightLogEntryDTO.self)
                    #expect(entry.id != nil)
                    #expect(entry.weight == 61.4)
                    #expect(entry.loggedAt != nil)

                    let saved = try await WeightEntryModel.query(on: app.db)
                        .filter(\.$user.$id == userID)
                        .all()
                    #expect(saved.count == 1)
                    #expect(saved.first?.weight == 61.4)
                }
            )
        }
    }

    @Test("POST /tracking/weight logs weight with explicit loggedAt and returns created")
    func logWeightWithExplicitLoggedAtReturnsCreated() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)
            let formatter = ISO8601DateFormatter()
            let loggedAt = try #require(formatter.date(from: "2026-11-30T08:00:00Z"))

            try await app.testing().test(
                .POST,
                "/tracking/weight",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(CreateWeightEntryDTO(weight: 62.0, loggedAt: loggedAt))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .created)
                    let entry = try res.content.decode(WeightLogEntryDTO.self)
                    #expect(entry.id != nil)
                    #expect(entry.weight == 62.0)
                    #expect(entry.loggedAt != nil)
                }
            )
        }
    }
}
