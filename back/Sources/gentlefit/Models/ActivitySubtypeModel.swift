//
//  ActivitySubtypeModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class ActivitySubtypeModel: Model, Content, @unchecked Sendable {
    static let schema = "activity_subtypes"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String

    @Parent(key: "activity_type_id")
    var activityType: ActivityTypeModel

    @Children(for: \.$activitySubtype)
    var activities: [ActivityModel]

    init() {}

    init(id: UUID? = nil, name: String, activityTypeID: ActivityTypeModel.IDValue) {
        self.id = id
        self.name = name
        self.$activityType.id = activityTypeID
    }
}

extension ActivitySubtypeModel {
    func toDTO() -> ActivitySubTypeDTO {
        ActivitySubTypeDTO(
            id: id,
            name: name,
            activityTypeID: $activityType.id
        )
    }
}
