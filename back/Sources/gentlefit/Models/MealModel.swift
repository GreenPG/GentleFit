//
//  MealModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class MealModel: Model, Content, @unchecked Sendable {
    static let schema = "meals"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "type")
    var type: String

    @Field(key: "date")
    var date: Date

    @Parent(key: "user_id")
    var user: UserModel

    @Siblings(through: MealFoodModel.self, from: \.$meal, to: \.$food)
    var foods: [FoodModel]

    init() {}

    init(id: UUID? = nil, type: String, date: Date, userID: UserModel.IDValue) {
        self.id = id
        self.type = type
        self.date = date
        self.$user.id = userID
    }
}
