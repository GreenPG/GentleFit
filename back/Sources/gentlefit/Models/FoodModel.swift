//
//  FoodModel.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor

final class FoodModel: Model, Content, @unchecked Sendable {
    static let schema = "foods"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "name")
    var name: String

    @Field(key: "calories_per_100g")
    var caloriesPer100g: Double

    @Field(key: "proteins_per_100g")
    var proteinsPer100g: Double

    @Field(key: "glucids_per_100g")
    var glucidsPer100g: Double

    @Field(key: "food_lipids")
    var foodLipids: Double

    @Siblings(through: MealFoodModel.self, from: \.$food, to: \.$meal)
    var meals: [MealModel]

    init() {}

    init(id: UUID? = nil, name: String, caloriesPer100g: Double, proteinsPer100g: Double, glucidsPer100g: Double, foodLipids: Double) {
        self.id = id
        self.name = name
        self.caloriesPer100g = caloriesPer100g
        self.proteinsPer100g = proteinsPer100g
        self.glucidsPer100g = glucidsPer100g
        self.foodLipids = foodLipids
    }
}
