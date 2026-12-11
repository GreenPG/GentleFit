//
//  CreateFoodDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Foundation

struct CreateFoodDTO: Encodable {
    var name: String
    var caloriesPer100g: Int
    var proteinsPer100g: Int
    var carbsPer100g: Int
    var fatsPer100g: Int
}

