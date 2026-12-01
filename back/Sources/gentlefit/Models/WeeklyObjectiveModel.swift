//
//  WeeklyObjectiveModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class WeeklyObjectiveModel: Model, Content, @unchecked Sendable {
    static let schema = "weekly_objectives"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "start")
    var start: Date

    @Field(key: "end")
    var end: Date

    @Field(key: "type")
    var type: String

    @Field(key: "goal")
    var goal: Int

    @Parent(key: "user_id")
    var user: UserModel

    init() {}

    init(id: UUID? = nil, start: Date, end: Date, type: String, goal: Int, userID: UserModel.IDValue) {
        self.id = id
        self.start = start
        self.end = end
        self.type = type
        self.goal = goal
        self.$user.id = userID
    }
}
