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

    @Children(for: \.$meal)
    var mealFoods: [MealFoodModel]

//    @Siblings(through: MealFoodModel.self, from: \.$meal, to: \.$food)
//    var foods: [FoodModel]

    init() {}

    init(id: UUID? = nil, type: String, date: Date, userID: UserModel.IDValue) {
        self.id = id
        self.type = type
        self.date = date
        self.$user.id = userID
    }
}

extension MealModel {
    func toDTO() throws -> MealDTO {

        print(self)
        let totalCalories = mealFoods.map( { $0.getCalculatedCalories() }).reduce(0, +)
        let totalProteins = mealFoods.map( { $0.getCalculatedProteins() }).reduce(0, +)
        let totalFats = mealFoods.map( { $0.getCalculatedFats() }).reduce(0, +)
        let totalCarbs = mealFoods.map( { $0.getCalculatedCarbs() }).reduce(0, +)

        return MealDTO(
            id: id!,
            userId: try user.requireID(),
            mealType: MealType(rawValue: type)!,
            mealDate: date,
            foods: try mealFoods.map( { try $0.toDTO() }),
            totalCalories: totalCalories,
            totalProteins: totalProteins,
            totalCarbs: totalCarbs,
            totalFats: totalFats
        )
    }
}
