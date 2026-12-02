//
//  ActivityModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class ActivityModel: Model, Content, @unchecked Sendable {
    static let schema = "activities"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "duration")
    var duration: Int

    @Field(key: "consumed_calories")
    var consumedCalories: Int

    @Field(key: "date")
    var date: Date

    @Parent(key: "activity_subtype_id")
    var activitySubtype: ActivitySubtypeModel

    @Parent(key: "user_id")
    var user: UserModel

    init() {}

    init(id: UUID? = nil, duration: Int, consumedCalories: Int, date: Date, activitySubtypeID: ActivitySubtypeModel.IDValue, userID: UserModel.IDValue) {
        self.id = id
        self.duration = duration
        self.consumedCalories = consumedCalories
        self.date = date
        self.$activitySubtype.id = activitySubtypeID
        self.$user.id = userID
    }
}

extension ActivityModel {
    func toDTO() -> ActivityDTO {
        ActivityDTO(
            id: id,
            userID: $user.id,
            activitySubTypeID: $activitySubtype.id,
            activityName: $activitySubtype.value?.name ?? "",
            durationInSeconds: duration,
            caloriesBurned: consumedCalories,
            activityDate: date
        )
    }
}
