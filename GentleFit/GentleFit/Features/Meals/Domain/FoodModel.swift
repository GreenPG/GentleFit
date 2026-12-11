//
//  FoodModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//

import Foundation

struct FoodModel: Identifiable, Equatable {
    let id: UUID
    let name: String
    let quantityInGrams: Int
    let caloriesPer100g: Int
    let proteinsPer100g: Int
    let carbsPer100g: Int
    let fatsPer100g: Int

    init(id: UUID = UUID(), name: String, quantityInGrams: Int, calories: Int, caloriesPer100g: Int, proteinsPer100g: Int, carbsPer100g: Int, fatsPer100g: Int) {
        self.id = id
        self.name = name
        self.quantityInGrams = quantityInGrams
        self.caloriesPer100g = caloriesPer100g
        self.proteinsPer100g = proteinsPer100g
        self.carbsPer100g = carbsPer100g
        self.fatsPer100g = fatsPer100g
    }
}

extension FoodModel {
    func getCalories() -> Int {
        (caloriesPer100g * quantityInGrams) / 100
    }

    func getProteins() -> Int {
        (proteinsPer100g * quantityInGrams) / 100
    }

    func getCarbs() -> Int {
        (carbsPer100g * quantityInGrams) / 100
    }

    func getFats() -> Int {
        (fatsPer100g * quantityInGrams) / 100
    }
}
