//
//  DailyNutritionalTargetModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class DailyNutritionalTargetModel: Model, Content, @unchecked Sendable {
    static let schema = "daily_nutritional_targets"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "calories")
    var calories: Int

    @Field(key: "proteins")
    var proteins: Int

    @Field(key: "lipids")
    var lipids: Int

    @Field(key: "glucids")
    var glucids: Int

    @Parent(key: "user_id")
    var user: UserModel

    init() {}

    init(id: UUID? = nil, calories: Int, proteins: Int, lipids: Int, glucids: Int, userID: UserModel.IDValue) {
        self.id = id
        self.calories = calories
        self.proteins = proteins
        self.lipids = lipids
        self.glucids = glucids
        self.$user.id = userID
    }
}
