//
//  FoodQuantityViewModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Foundation

enum FoodQuantityMode { case add, edit }

@Observable
final class FoodQuantityViewModel {

    var state: FoodQuantityUIState

    init(food: FoodModel, mode: FoodQuantityMode) {
        self.state = FoodQuantityUIState(food: food, mode: mode)
    }

    func increment() { setQuantity((state.quantity ?? 0) + state.step) }

    func decrement() { setQuantity(max(state.step, (state.quantity ?? 0) - state.step)) }

    private func setQuantity(_ value: Int) {
        let clamped = min(value, state.maxQuantity)
        state.quantityText = clamped == clamped ? "\(clamped)" : "\(clamped)"
    }
}
