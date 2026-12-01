//
//  CreateActivitySubtype.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateActivitySubtype: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("activity_subtypes")
            .id()
            .field("name", .string, .required)
            .field("activity_type_id", .uuid, .required, .references("activity_types", "id", onDelete: .cascade))
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("activity_subtypes").delete()
    }
}
