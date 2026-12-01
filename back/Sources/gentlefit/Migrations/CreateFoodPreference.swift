//
//  CreateFoodPreference.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateFoodPreference: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("food_preferences")
            .id()
            .field("name", .string, .required)
            .unique(on: "name")
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("food_preferences").delete()
    }
}
