//
//  MealDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Foundation

struct MealDTO: Decodable {
    var id: UUID
    var userID: UUID
    var mealType: String
    var mealDate: Date
    var foods: [FoodDTO]
    var totalCalories: Int
    var totalProteins: Int
    var totalCarbs: Int
    var totalFats: Int
}

extension MealDTO {
    func toModel() -> MealModel {
        MealModel(
            id: id,
            type: MealType(rawValue: mealType) ?? .snack,
            date: mealDate,
            foods: foods.map( {$0.toModel() })
        )
    }
}
