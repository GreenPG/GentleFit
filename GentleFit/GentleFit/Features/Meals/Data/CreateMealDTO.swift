//
//  CreateMealDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Foundation

struct CreateMealDTO: Encodable {
    var mealType: String
    var mealDate: String
    var foods: [FoodDTO]
}
