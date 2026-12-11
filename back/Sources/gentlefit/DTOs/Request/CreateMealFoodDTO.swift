//
//  CreateMealFoodDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Vapor

struct CreateMealFoodDTO: Content, Validatable {
    let foodId: UUID
    let quantity: Int
    let unit: FoodUnit?

    static func validations(_ validations: inout Validations) {
        validations.add("quantity", as: Int.self, is: .range(1...))
    }
}
