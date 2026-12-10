//
//  MealDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 09/12/2026.
//

import Vapor

enum MealType: String, Content, CaseIterable {
    case breakfast
    case lunch
    case dinner
    case snack
}

struct MealDTO: Content {
    let id: UUID
    let userId: UUID
    let mealType: MealType
    let mealDate: Date
    let foods: [MealFoodDTO]
    let totalCalories: Int
    let totalProteins: Int
    let totalCarbs: Int
    let totalFats: Int
}
