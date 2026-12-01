//
//  MealFoodModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class MealFoodModel: Model, Content, @unchecked Sendable {
    static let schema = "is_composed_of"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "meal_id")
    var meal: MealModel

    @Parent(key: "food_id")
    var food: FoodModel

    @Field(key: "quantity")
    var quantity: Int

    @Field(key: "quantity_type")
    var quantityType: String

    init() {}

    init(id: UUID? = nil, mealID: MealModel.IDValue, foodID: FoodModel.IDValue, quantity: Int, quantityType: String) {
        self.id = id
        self.$meal.id = mealID
        self.$food.id = foodID
        self.quantity = quantity
        self.quantityType = quantityType
    }
}
