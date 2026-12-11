//
//  FoodModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//

import Foundation

struct FoodItemModel: FoodProtocol {
    let id: UUID
    let name: String
    let caloriesPer100g: Int
    let proteinsPer100g: Int
    let carbsPer100g: Int
    let fatsPer100g: Int

    init(id: UUID = UUID(), name: String, caloriesPer100g: Int, proteinsPer100g: Int, carbsPer100g: Int, fatsPer100g: Int) {
        self.id = id
        self.name = name
        self.caloriesPer100g = caloriesPer100g
        self.proteinsPer100g = proteinsPer100g
        self.carbsPer100g = carbsPer100g
        self.fatsPer100g = fatsPer100g
    }
}

extension FoodItemModel {

    func toDTO() -> FoodItemDTO {
        FoodItemDTO(
            id: id,
            name: name,
            caloriesPer100g: caloriesPer100g,
            proteinsPer100g: proteinsPer100g,
            carbsPer100g: carbsPer100g,
            fatsPer100g: fatsPer100g
        )
    }

    func toCreateDTO() -> CreateFoodDTO {
        CreateFoodDTO(
            name: name,
            caloriesPer100g: caloriesPer100g,
            proteinsPer100g: proteinsPer100g,
            carbsPer100g: carbsPer100g,
            fatsPer100g: fatsPer100g
        )
    }

    func toFoodModel(with quantity: Int = 0) -> FoodModel {
        FoodModel(
            id: id,
            name: name,
            quantityInGrams: quantity,
            caloriesPer100g: caloriesPer100g,
            proteinsPer100g: proteinsPer100g,
            carbsPer100g: carbsPer100g,
            fatsPer100g: fatsPer100g
        )
    }
}
