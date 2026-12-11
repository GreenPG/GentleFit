//
//  MealModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//

import Foundation

//struct MacroValues: Equatable {
//    var proteins: Double
//    var carbohydrates: Double
//    var lipids: Double
//
//    static let zero = MacroValues(proteins: 0, carbohydrates: 0, lipids: 0)
//
//    subscript(macro: Macronutrient) -> Double {
//        switch macro {
//        case .protein: proteins
//        case .carbohydrates: carbohydrates
//        case .lipids: lipids
//        }
//    }
//
//    static func + (lhs: MacroValues, rhs: MacroValues) -> MacroValues {
//        MacroValues(
//            proteins: lhs.proteins + rhs.proteins,
//            carbohydrates: lhs.carbohydrates + rhs.carbohydrates,
//            lipids: lhs.lipids + rhs.lipids
//        )
//    }
//}



struct MealModel: Identifiable, Equatable {
    let id: UUID
    let name: String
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

/// Apports nutritionnels agrégés sur une journée.
//struct DailyNutrition: Equatable {
//    let calories: Double
//    let macros: MacroValues
//
//    init(meals: [Meal]) {
//        calories = meals.reduce(0) { $0 + $1.calories }
//        macros = meals.reduce(.zero) { $0 + $1.macros }
//    }
//}
