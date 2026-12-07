//
//  UsersController.swift
//  gentlefit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Fluent
import JWT
import Vapor

struct UsersController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let users = routes
            .grouped("users")
            .grouped(JWTMiddleware())

        users.get("me", use: getMe)
        users.put("me", use: updateMe)
    }

    func getMe(req: Request) async throws -> UserDTO {
        let payload = try req.auth.require(UserPayload.self)
        let user = try await fetchUserWithRelations(id: payload.id, on: req.db)
        return try user.toDTO()
    }

    func updateMe(req: Request) async throws -> UserDTO {
        let payload = try req.auth.require(UserPayload.self)
        let input = try req.content.decode(UpdateUserProfileDTO.self)

        guard let user = try await UserModel.find(payload.id, on: req.db) else {
            throw Abort(.notFound, reason: "User not found")
        }
        let userID = try user.requireID()

        if let firstName = input.firstName {
            let trimmed = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else {
                throw Abort(.badRequest, reason: "firstName cannot be empty")
            }
            user.firstName = trimmed
        }

        if let lastName = input.lastName {
            let trimmed = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else {
                throw Abort(.badRequest, reason: "lastName cannot be empty")
            }
            user.lastName = trimmed
        }

        if let email = input.email {
            let emailRegex = try Regex("[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}")
            guard email.contains(emailRegex) else {
                throw Abort(.badRequest, reason: "Wrong email")
            }
            if email != user.email,
               try await UserModel.query(on: req.db).filter(\.$email == email).first() != nil {
                throw Abort(.conflict, reason: "Email already used")
            }
            user.email = email
        }

        if let password = input.password {
            guard password.count >= 8 else {
                throw Abort(.badRequest, reason: "Password must be at least 8 characters")
            }
            user.password = try Bcrypt.hash(password)
        }

        if let height = input.height {
            guard height > 0 else {
                throw Abort(.badRequest, reason: "Height must be positive")
            }
            user.height = height
        }

        if let gender = input.gender {
            user.gender = gender.rawValue
        }

        if let healthGoalID = input.healthGoalID {
            guard try await HealthObjectiveModel.find(healthGoalID, on: req.db) != nil else {
                throw Abort(.badRequest, reason: "Health goal doesn't exist")
            }
            user.$healthObjective.id = healthGoalID
        }

        if let preferenceIDs = input.dietaryPreferences {
            let uniqueIDs = Array(Set(preferenceIDs))
            if !uniqueIDs.isEmpty {
                let existingCount = try await FoodPreferenceModel
                    .query(on: req.db)
                    .filter(\.$id ~~ uniqueIDs)
                    .count()
                guard existingCount == uniqueIDs.count else {
                    throw Abort(.badRequest, reason: "Dietary preference doesn't exist")
                }
            }
            try await UserFoodPreferenceModel
                .query(on: req.db)
                .filter(\.$user.$id == userID)
                .delete()
            for preferenceID in uniqueIDs {
                try await UserFoodPreferenceModel(
                    foodPreferenceID: preferenceID,
                    userID: userID
                ).save(on: req.db)
            }
        }

        try await user.save(on: req.db)
        let updatedUser = try await fetchUserWithRelations(id: userID, on: req.db)
        return try updatedUser.toDTO()
    }

    private func fetchUserWithRelations(id: UUID, on db: any Database) async throws -> UserModel {
        guard let user = try await UserModel
            .query(on: db)
            .filter(\.$id == id)
            .with(\.$weightEntries)
            .with(\.$healthObjective)
            .with(\.$foodPreferences)
            .first() else {
            throw Abort(.notFound, reason: "User not found")
        }
        return user
    }
}
