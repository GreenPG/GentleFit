//
//  MealFoodDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 10/12/2026.
//

import Vapor

enum FoodUnit: String, Content, CaseIterable {
    case grams
    case units
}

struct MealFoodDTO: Content {
    var foodID: UUID
    var foodName: String
    var unit:  FoodUnit
    var quantity: Int
    let calculatedCalories: Int
    let calculatedProteins: Int
    let calculatedCarbs: Int
    let calculatedFats: Int
}
