//
//  FoodQuantityUIState.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Foundation

struct FoodQuantityUIState {
    var quantityText: String = "0"
    let food: FoodModel
    let mode: FoodQuantityMode
    let step: Int = 10
    let maxQuantity: Int = 10_000

    var quantity: Int? {
        let normalized = quantityText.replacingOccurrences(of: ",", with: ".")
        guard let value = Int(normalized), value > 0, value <= maxQuantity else { return nil }
        return value
    }

    var isValid: Bool { quantity != nil }

    var previewFood: FoodModel {
        food.withQuantity(quantity ?? 0)
    }

    var confirmTitle: String { mode == .add ? "Ajouter" : "Enregistrer" }
}
