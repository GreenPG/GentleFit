//
//  CreateMealDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Vapor

struct CreateMealDTO: Content, Validatable {
    let mealType: MealType
    let mealDate: Date?
    let foods: [CreateMealFoodDTO]

    static func validations(_ validations: inout Validations) {
        validations.add("foods", as: [CreateMealFoodDTO].self, is: !.empty)
        validations.add(each: "foods") { _, foodValidations in
            CreateMealFoodDTO.validations(&foodValidations)
        }
    }
}
