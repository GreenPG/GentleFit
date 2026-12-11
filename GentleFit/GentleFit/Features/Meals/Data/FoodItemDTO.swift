//
//  FoodDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Foundation

struct FoodItemDTO: Codable {
    var id: UUID
    var name: String
    var caloriesPer100g: Int
    var proteinsPer100g: Int
    var carbsPer100g: Int
    var fatsPer100g: Int
}

extension FoodItemDTO {
    func toModel() -> FoodItemModel {
        FoodItemModel(
            id: id,
            name: name,
            caloriesPer100g: caloriesPer100g,
            proteinsPer100g: proteinsPer100g,
            carbsPer100g: carbsPer100g,
            fatsPer100g: fatsPer100g
        )
    }
}
