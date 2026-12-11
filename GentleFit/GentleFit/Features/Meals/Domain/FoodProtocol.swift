//
//  FoodProtocol.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Foundation

protocol FoodProtocol: Identifiable, Equatable {
    var id: UUID { get }
    var name: String { get }
    var caloriesPer100g: Int { get }
    var proteinsPer100g: Int { get }
    var carbsPer100g: Int { get }
    var fatsPer100g: Int { get }
}
