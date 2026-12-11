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
    var caloriesPer100g: Int

    @Field(key: "proteins_per_100g")
    var proteinsPer100g: Int

    @Field(key: "glucids_per_100g")
    var glucidsPer100g: Int

    @Field(key: "fats_per_100g")
    var fatsPer100g: Int

    @Children(for: \.$food)
    var mealFoods: [MealFoodModel]

    init() {}

    init(id: UUID? = nil, name: String, caloriesPer100g: Int, proteinsPer100g: Int, glucidsPer100g: Int, fatsPer100g: Int) {
        self.id = id
        self.name = name
        self.caloriesPer100g = caloriesPer100g
        self.proteinsPer100g = proteinsPer100g
        self.glucidsPer100g = glucidsPer100g
        self.fatsPer100g = fatsPer100g
    }
}

extension FoodModel {
    func toDTO() throws -> FoodDTO {
        FoodDTO(
            id: try requireID(),
            name: name,
            caloriesPer100g: caloriesPer100g,
            proteinsPer100g: proteinsPer100g,
            carbsPer100g: glucidsPer100g,
            fatsPer100g: fatsPer100g
        )
    }
}
