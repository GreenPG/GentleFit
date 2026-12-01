//
//  CreateWeightEntry.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateWeightEntry: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("weight_entries")
            .id()
            .field("weight", .double, .required)
            .field("created_at", .datetime)
            .field("user_id", .uuid, .required, .references("users", "id", onDelete: .cascade))
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("weight_entries").delete()
    }
}
