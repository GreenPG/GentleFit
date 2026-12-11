//
//  DailyNutritionModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//

import Foundation

struct DailyNutrition: Equatable {
    let calories: Int
    let proteins: Int
    let carbs: Int
    let fats: Int

    init(meals: [MealModel]) {
        calories = meals.reduce(0) { $0 + $1.calories }
        proteins = meals.reduce(0) { $0 + $1.proteins }
        carbs = meals.reduce(0) { $0 + $1.carbs }
        fats = meals.reduce(0) { $0 + $1.fats }
    }
}
