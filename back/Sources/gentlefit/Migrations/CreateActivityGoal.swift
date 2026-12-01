//
//  CreateActivityGoal.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateActivityGoal: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("activity_goals")
            .id()
            .field("metric", .string, .required)
            .field("target", .int, .required)
            .field("start", .datetime, .required)
            .field("end_date", .datetime)
            .field("periodicity", .string, .required)
            .field("user_id", .uuid, .required, .references("users", "id", onDelete: .cascade))
            .field("activity_type_id", .uuid, .required, .references("activity_types", "id", onDelete: .cascade))
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("activity_goals").delete()
    }
}
