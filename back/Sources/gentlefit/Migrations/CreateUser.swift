//
//  CreateUser.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateUser: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("users")
            .id()
            .field("first_name", .string, .required)
            .field("last_name", .string, .required)
            .field("email", .string, .required)
            .field("password_hash", .string, .required)
            .field("height", .int)
            .field("gender", .string)
            .field("health_objective_id", .uuid, .references("health_objectives", "id", onDelete: .setNull))
            .unique(on: "email")
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("users").delete()
    }
}
