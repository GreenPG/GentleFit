//
//  CreateFodd.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent

struct CreateFood: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("foods")
            .id()
            .field("name", .string, .required)
            .field("calories_per_100g", .double, .required)
            .field("proteins_per_100g", .double, .required)
            .field("glucids_per_100g", .double, .required)
            .field("food_lipids", .double, .required)
            .create()
    }
    func revert(on database: any Database) async throws {
        try await database.schema("foods").delete()
    }
}
