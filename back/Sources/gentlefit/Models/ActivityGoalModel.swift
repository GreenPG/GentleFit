//
//  ActivityGoalModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class ActivityGoalModel: Model, Content, @unchecked Sendable {
    static let schema = "activity_goals"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "metric")
    var metric: String

    @Field(key: "target")
    var target: Int

    @Field(key: "start")
    var start: Date

    @OptionalField(key: "end_date")
    var endDate: Date?

    @Field(key: "periodicity")
    var periodicity: String

    @Parent(key: "user_id")
    var user: UserModel

    @OptionalParent(key: "activity_type_id")
    var activityType: ActivityTypeModel?

    init() {}

    init(id: UUID? = nil, metric: String, target: Int, start: Date, endDate: Date? = nil, periodicity: String, userID: UserModel.IDValue, activityTypeID: ActivityTypeModel.IDValue) {
        self.id = id
        self.metric = metric
        self.target = target
        self.start = start
        self.endDate = endDate
        self.periodicity = periodicity
        self.$user.id = userID
        self.$activityType.id = activityTypeID
    }
}
