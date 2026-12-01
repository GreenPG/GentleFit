//
//  CreateWeeklyObjective.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateWeeklyObjective: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("weekly_objectives")
            .id()
            .field("start", .datetime, .required)
            .field("end", .datetime, .required)
            .field("type", .string, .required)
            .field("goal", .int, .required)
            .field("user_id", .uuid, .required, .references("users", "id", onDelete: .cascade))
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("weekly_objectives").delete()
    }
}
