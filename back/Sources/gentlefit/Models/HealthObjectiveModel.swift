//
//  HealthObjectiveModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class HealthObjectiveModel: Model, Content, @unchecked Sendable {
    static let schema = "health_objectives"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String

    @Children(for: \.$healthObjective)
    var users: [UserModel]

    init() {}

    init(id: UUID? = nil, name: String) {
        self.id = id
        self.name = name
    }
}

extension HealthObjectiveModel {
    func toDTO() -> HealthGoalDTO? {
        guard let id else { return nil }
        return HealthGoalDTO(id: id, name: name)
    }
}
