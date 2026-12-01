//
//  CreateHasFoodPreference.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateUserFoodPreference: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("user_food_preferences")
            .id()
            .field("food_preference_id", .uuid, .required, .references("food_preferences", "id", onDelete: .cascade))
            .field("user_id", .uuid, .required, .references("users", "id", onDelete: .cascade))
            .unique(on: "food_preference_id", "user_id")
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("user_food_preferences").delete()
    }
}
