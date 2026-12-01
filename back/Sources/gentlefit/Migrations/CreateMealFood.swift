//
//  CreateIsComposedOf.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateMealFood: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("meal_food")
            .id()
            .field("meal_id", .uuid, .required, .references("meals", "id", onDelete: .cascade))
            .field("food_id", .uuid, .required, .references("foods", "id", onDelete: .cascade))
            .field("quantity", .int, .required)
            .field("quantity_type", .string, .required)
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("meal_food").delete()
    }
}
