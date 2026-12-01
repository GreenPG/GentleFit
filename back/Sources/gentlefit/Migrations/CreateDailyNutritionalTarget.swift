//
//  CreateDailyNutritionalTarget.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateDailyNutritionalTarget: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("daily_nutritional_targets")
            .id()
            .field("calories", .double, .required)
            .field("proteins", .double, .required)
            .field("lipids", .double, .required)
            .field("glucids", .double, .required)
            .field("user_id", .uuid, .required, .references("users", "id", onDelete: .cascade))
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("daily_nutritional_targets").delete()
    }
}
