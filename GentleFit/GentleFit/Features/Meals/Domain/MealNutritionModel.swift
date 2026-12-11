//
//  DailyNutritionModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//

import Foundation

struct MealNutrition: Equatable {
    let calories: Int
    let proteins: Int
    let carbs: Int
    let fats: Int

    init(foods: [FoodModel]) {
        calories = foods.reduce(0) { $0 + $1.getCalories() }
        proteins = foods.reduce(0) { $0 + $1.getProteins() }
        carbs = foods.reduce(0) { $0 + $1.getCarbs() }
        fats = foods.reduce(0) { $0 + $1.getFats() }
    }
}
