//
//  MealFoodModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class MealFoodModel: Model, Content, @unchecked Sendable {
    static let schema = "meal_food"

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

extension MealFoodModel {
    func toDTO() throws -> MealFoodDTO {
        MealFoodDTO(
            foodID: try food.requireID(),
            foodName: food.name,
            unit: FoodUnit(rawValue: quantityType) ?? .grams,
            quantity: quantity,
            calculatedCalories: getCalculatedCalories(),
            calculatedProteins: getCalculatedProteins(),
            calculatedCarbs: getCalculatedCarbs(),
            calculatedFats: getCalculatedFats(),
        )
    }
}

extension MealFoodModel {
    func getCalculatedCalories() -> Int {
        (food.caloriesPer100g * quantity) / 100
    }
    func getCalculatedProteins() -> Int {
        (food.proteinsPer100g * quantity) / 100
    }
    func getCalculatedFats() -> Int {
        (food.fatsPer100g * quantity) / 100
    }
    func getCalculatedCarbs() -> Int {
        (food.glucidsPer100g * quantity) / 100
    }
}
