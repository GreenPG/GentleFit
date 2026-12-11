//
//  FoodDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Foundation

struct FoodDTO: Codable {
    var foodId: UUID
    var name: String
    var quantity: Int
    var unity: String
    var caloriesPer100g: Int
    var proteinsPer100g: Int
    var carbsPer100g: Int
    var fatsPer100g: Int
}

extension FoodDTO {
    func toModel() -> FoodModel {
        FoodModel(
            id: foodId,
            name: name,
            quantityInGrams: quantity,
            caloriesPer100g: caloriesPer100g,
            proteinsPer100g: proteinsPer100g,
            carbsPer100g: carbsPer100g,
            fatsPer100g: fatsPer100g
        )
    }
}
