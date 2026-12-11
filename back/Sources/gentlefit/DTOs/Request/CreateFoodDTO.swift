//
//  CreateFoodDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Vapor

struct CreateFoodDTO: Content, Validatable {
    let name: String
    let caloriesPer100g: Int
    let proteinsPer100g: Int
    let carbsPer100g: Int
    let fatsPer100g: Int

    static func validations(_ validations: inout Validations) {
        validations.add("name", as: String.self, is: !.empty)
        validations.add("caloriesPer100g", as: Float.self, is: .range(0...))
        validations.add("proteinsPer100g", as: Float.self, is: .range(0...))
        validations.add("carbsPer100g", as: Float.self, is: .range(0...))
        validations.add("fatsPer100g", as: Float.self, is: .range(0...))
    }
}
