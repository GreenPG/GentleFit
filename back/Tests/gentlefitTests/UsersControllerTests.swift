//
//  UsersControllerTests.swift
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

@Suite("UsersController tests", .serialized)
struct UsersControllerTests {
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


    @Test("GET /users/me without token returns unauthorized")
    func getMeWithoutTokenReturnsUnauthorized() async throws {
        try await withApp { app in
            try await app.testing().test(
                .GET,
                "/users/me",
                afterResponse: { res async throws in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }

    @Test("GET /users/me with invalid token returns unauthorized")
    func getMeWithInvalidTokenReturnsUnauthorized() async throws {
        try await withApp { app in
            try await app.testing().test(
                .GET,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: "invalid.jwt.token")
                },
                afterResponse: { res async throws in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }

    @Test("GET /users/me when user does not exist returns not found")
    func getMeWhenUserNotFoundReturnsNotFound() async throws {
        try await withApp { app in
            let signer = JWTSigner.hs256(key: "test-secret-key")
            let token = try signer.sign(UserPayload(id: UUID()))

            try await app.testing().test(
                .GET,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .notFound)
                }
            )
        }
    }

    @Test("GET /users/me returns minimal user profile")
    func getMeReturnsMinimalUserProfile() async throws {
        try await withApp { app in
            let (loggedInUser, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .GET,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let profile = try res.content.decode(UserDTO.self)
                    #expect(profile.id == loggedInUser.id)
                    #expect(profile.firstName == "Camille")
                    #expect(profile.lastName == "Dupont")
                    #expect(profile.email == "camille@example.com")
                    #expect(profile.height == nil)
                    #expect(profile.weight == nil)
                    #expect(profile.gender == nil)
                    #expect(profile.healthGoal == nil)
                    #expect(profile.dietaryPreferences.isEmpty)
                }
            )
        }
    }

    @Test("GET /users/me returns full user profile with relations")
    func getMeReturnsFullUserProfile() async throws {
        try await withApp { app in
            let (loggedInUser, token) = try await registerAndLogin(app)
            let userID = try #require(loggedInUser.id)

            let objective = HealthObjectiveModel(name: "Lose weight")
            try await objective.save(on: app.db)
            let objectiveID = try objective.requireID()

            let user = try #require(try await UserModel.find(userID, on: app.db))
            user.height = 168
            user.gender = "female"
            user.$healthObjective.id = objectiveID
            try await user.save(on: app.db)

            let weightEntry = WeightEntryModel(weight: 62.5, userID: userID)
            try await weightEntry.save(on: app.db)

            let vegan = FoodPreferenceModel(name: "Vegan")
            let glutenFree = FoodPreferenceModel(name: "Gluten-free")
            try await vegan.save(on: app.db)
            try await glutenFree.save(on: app.db)
            let veganID = try vegan.requireID()
            let glutenFreeID = try glutenFree.requireID()

            try await UserFoodPreferenceModel(
                foodPreferenceID: veganID,
                userID: userID
            ).save(on: app.db)
            try await UserFoodPreferenceModel(
                foodPreferenceID: glutenFreeID,
                userID: userID
            ).save(on: app.db)

            try await app.testing().test(
                .GET,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let profile = try res.content.decode(UserDTO.self)
                    #expect(profile.id == userID)
                    #expect(profile.firstName == "Camille")
                    #expect(profile.lastName == "Dupont")
                    #expect(profile.email == "camille@example.com")
                    #expect(profile.height == 168)
                    #expect(profile.weight == 62.5)
                    #expect(profile.gender == "female")
                    #expect(profile.healthGoal?.id == objectiveID)
                    #expect(profile.healthGoal?.name == "Lose weight")
                    #expect(profile.dietaryPreferences.count == 2)
                    #expect(Set(profile.dietaryPreferences.map(\.id)) == [veganID, glutenFreeID])
                    #expect(Set(profile.dietaryPreferences.map(\.name)) == ["Vegan", "Gluten-free"])
                }
            )
        }
    }

    @Test("PUT /users/me without token returns unauthorized")
    func updateMeWithoutTokenReturnsUnauthorized() async throws {
        try await withApp { app in
            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: "Martin",
                            firstName: nil,
                            email: nil,
                            password: nil,
                            height: nil,
                            gender: nil,
                            healthGoalID: nil,
                            dietaryPreferences: nil
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }

    @Test("PUT /users/me when user does not exist returns not found")
    func updateMeWhenUserNotFoundReturnsNotFound() async throws {
        try await withApp { app in
            let signer = JWTSigner.hs256(key: "test-secret-key")
            let token = try signer.sign(UserPayload(id: UUID()))

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: "Martin",
                            firstName: nil,
                            email: nil,
                            password: nil,
                            height: nil,
                            gender: nil,
                            healthGoalID: nil,
                            dietaryPreferences: nil
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .notFound)
                }
            )
        }
    }

    @Test("PUT /users/me updates all profile fields")
    func updateMeUpdatesAllFields() async throws {
        try await withApp { app in
            let (loggedInUser, token) = try await registerAndLogin(app)
            let userID = try #require(loggedInUser.id)

            let objective = HealthObjectiveModel(name: "Muscle gain")
            try await objective.save(on: app.db)
            let objectiveID = try objective.requireID()

            let vegan = FoodPreferenceModel(name: "Vegan")
            try await vegan.save(on: app.db)
            let veganID = try vegan.requireID()

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: "Martin",
                            firstName: "Alice",
                            email: "alice.martin@example.com",
                            password: "newpassword123",
                            height: 172,
                            gender: .female,
                            healthGoalID: objectiveID,
                            dietaryPreferences: [veganID]
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let profile = try res.content.decode(UserDTO.self)
                    #expect(profile.id == userID)
                    #expect(profile.firstName == "Alice")
                    #expect(profile.lastName == "Martin")
                    #expect(profile.email == "alice.martin@example.com")
                    #expect(profile.height == 172)
                    #expect(profile.weight == nil)
                    #expect(profile.gender == "female")
                    #expect(profile.healthGoal?.id == objectiveID)
                    #expect(profile.healthGoal?.name == "Muscle gain")
                    #expect(profile.dietaryPreferences.count == 1)
                    #expect(profile.dietaryPreferences.first?.id == veganID)
                    #expect(profile.dietaryPreferences.first?.name == "Vegan")
                }
            )

            // Verify password was updated and works for login
            try await app.testing().test(
                .POST,
                "/auth/login",
                beforeRequest: { req in
                    try req.content.encode(LoginDTO(email: "alice.martin@example.com", password: "newpassword123"))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                }
            )
        }
    }

    @Test("PUT /users/me clears dietary preferences and preserves existing weight")
    func updateMeClearsDietaryPreferences() async throws {
        try await withApp { app in
            let (loggedInUser, token) = try await registerAndLogin(app)
            let userID = try #require(loggedInUser.id)

            let oldWeight = WeightEntryModel(weight: 70.0, userID: userID)
            try await oldWeight.save(on: app.db)

            let vegan = FoodPreferenceModel(name: "Vegan")
            try await vegan.save(on: app.db)
            try await UserFoodPreferenceModel(
                foodPreferenceID: try vegan.requireID(),
                userID: userID
            ).save(on: app.db)

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: nil,
                            firstName: nil,
                            email: nil,
                            password: nil,
                            height: nil,
                            gender: nil,
                            healthGoalID: nil,
                            dietaryPreferences: []
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let profile = try res.content.decode(UserDTO.self)
                    #expect(profile.weight == 70.0)
                    #expect(profile.dietaryPreferences.isEmpty)
                }
            )
        }
    }

    @Test("PUT /users/me with empty firstName returns bad request")
    func updateMeWithEmptyFirstNameReturnsBadRequest() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: nil,
                            firstName: "   ",
                            email: nil,
                            password: nil,
                            height: nil,
                            gender: nil,
                            healthGoalID: nil,
                            dietaryPreferences: nil
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("PUT /users/me with empty lastName returns bad request")
    func updateMeWithEmptyLastNameReturnsBadRequest() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: "",
                            firstName: nil,
                            email: nil,
                            password: nil,
                            height: nil,
                            gender: nil,
                            healthGoalID: nil,
                            dietaryPreferences: nil
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("PUT /users/me with malformed email returns bad request")
    func updateMeWithMalformedEmailReturnsBadRequest() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: nil,
                            firstName: nil,
                            email: "not-an-email",
                            password: nil,
                            height: nil,
                            gender: nil,
                            healthGoalID: nil,
                            dietaryPreferences: nil
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("PUT /users/me with email already in use returns conflict")
    func updateMeWithDuplicateEmailReturnsConflict() async throws {
        try await withApp { app in
            _ = try await registerUser(app, email: "other@example.com")
            let (_, token) = try await registerAndLogin(app, email: "camille@example.com")

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: nil,
                            firstName: nil,
                            email: "other@example.com",
                            password: nil,
                            height: nil,
                            gender: nil,
                            healthGoalID: nil,
                            dietaryPreferences: nil
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .conflict)
                }
            )
        }
    }

    @Test("PUT /users/me with short password returns bad request")
    func updateMeWithShortPasswordReturnsBadRequest() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: nil,
                            firstName: nil,
                            email: nil,
                            password: "short",
                            height: nil,
                            gender: nil,
                            healthGoalID: nil,
                            dietaryPreferences: nil
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("PUT /users/me with non-positive height returns bad request")
    func updateMeWithInvalidHeightReturnsBadRequest() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: nil,
                            firstName: nil,
                            email: nil,
                            password: nil,
                            height: 0,
                            gender: nil,
                            healthGoalID: nil,
                            dietaryPreferences: nil
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("PUT /users/me with invalid gender returns bad request")
    func updateMeWithInvalidGenderReturnsBadRequest() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    req.headers.contentType = .json
                    req.body = ByteBuffer(string: #"{"gender":"invalid"}"#)
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("PUT /users/me with unknown healthGoalID returns bad request")
    func updateMeWithUnknownHealthGoalReturnsBadRequest() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: nil,
                            firstName: nil,
                            email: nil,
                            password: nil,
                            height: nil,
                            gender: nil,
                            healthGoalID: UUID(),
                            dietaryPreferences: nil
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("PUT /users/me with unknown dietaryPreferences returns bad request")
    func updateMeWithUnknownDietaryPreferencesReturnsBadRequest() async throws {
        try await withApp { app in
            let (_, token) = try await registerAndLogin(app)

            try await app.testing().test(
                .PUT,
                "/users/me",
                beforeRequest: { req in
                    req.headers.bearerAuthorization = BearerAuthorization(token: token)
                    try req.content.encode(
                        UpdateUserProfileDTO(
                            lastName: nil,
                            firstName: nil,
                            email: nil,
                            password: nil,
                            height: nil,
                            gender: nil,
                            healthGoalID: nil,
                            dietaryPreferences: [UUID()]
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }
}
