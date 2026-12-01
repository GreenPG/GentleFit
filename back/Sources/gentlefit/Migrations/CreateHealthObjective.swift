//
//  CreateHealthObjective.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateHealthObjective: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("health_objectives")
            .id()
            .field("name", .string, .required)
            .unique(on: "name")
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("health_objectives").delete()
    }
}
