//
//  ActivityTypeModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class ActivityTypeModel: Model, Content, @unchecked Sendable {
    static let schema = "activity_types"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String

    @Children(for: \.$activityType)
    var subtypes: [ActivitySubtypeModel]

    @Children(for: \.$activityType)
    var goals: [ActivityGoalModel]

    init() {}

    init(id: UUID? = nil, name: String) {
        self.id = id
        self.name = name
    }
}
