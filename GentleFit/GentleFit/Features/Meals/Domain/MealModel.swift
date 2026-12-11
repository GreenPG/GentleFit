//
//  MealModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//

import Foundation

enum MealType: String, CaseIterable, Identifiable {
    case breakfast
    case lunch
    case dinner
    case snack

    var id: String { rawValue }

    var title: String {
        switch self {
        case .breakfast: "Petit Déjeuner"
        case .lunch: "Déjeuner"
        case .snack: "Collation"
        case .dinner: "Dîner"
        }
    }

}

struct MealModel: Identifiable, Equatable {
    let id: UUID
    let type: MealType
    var date: Date
    let foods: [FoodModel]

    var calories: Int {
        foods.reduce(0) { $0 + $1.getCalories()}
    }

    var proteins: Int {
        foods.reduce(0) { $0 + $1.getProteins()}
    }

    var carbs: Int {
        foods.reduce(0) { $0 + $1.getCarbs()}
    }

    var fats: Int {
        foods.reduce(0) { $0 + $1.getFats()}
    }
}

extension MealModel {
    func toCreateDTO() -> CreateMealDTO {
        CreateMealDTO(
            mealType: type.rawValue,
            mealDate: date.ISO8601Format(),
            foods: foods.map( { $0.toDTO() }))
    }
}
