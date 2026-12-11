//
//  FoodDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Vapor

struct FoodDTO: Content {
    let id: UUID
    let name: String
    let caloriesPer100g: Int
    let proteinsPer100g: Int
    let carbsPer100g: Int
    let fatsPer100g: Int
}
