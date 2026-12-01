//
//  CreateActivity.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateActivity: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("activities")
            .id()
            .field("duration", .int, .required)
            .field("consumed_calories", .int, .required)
            .field("date", .datetime, .required)
            .field("activity_subtype_id", .uuid, .required, .references("activity_subtypes", "id", onDelete: .restrict))
            .field("user_id", .uuid, .required, .references("users", "id", onDelete: .cascade))
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("activities").delete()
    }
}
