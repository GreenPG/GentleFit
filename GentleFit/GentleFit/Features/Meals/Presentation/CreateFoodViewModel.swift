//
//  CreateFoodViewModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Foundation

@Observable
final class CreateFoodViewModel {

    var state = CreateFoodUIState()
    private let repository = MealRepository()

    var canSave: Bool {
        !trimmedName.isEmpty
        && Self.number(from: state.caloriesText, emptyMeansZero: false) != nil
        && Self.number(from: state.proteinsText, emptyMeansZero: true) != nil
        && Self.number(from: state.carbohydratesText, emptyMeansZero: true) != nil
        && Self.number(from: state.lipidsText, emptyMeansZero: true) != nil
        && !state.isSaving
    }

    private var trimmedName: String { state.name.trimmingCharacters(in: .whitespacesAndNewlines) }

    func save() async -> FoodItemModel? {
        guard canSave,
              let kcal = Int(state.caloriesText),
              let p = Int(state.proteinsText),
              let c = Int(state.carbohydratesText),
              let l = Int(state.lipidsText)
        else { return nil }

        state.isSaving = true
        state.errorMessage = nil
        defer { state.isSaving = false }

        let food = FoodItemModel(
            name: trimmedName,
            caloriesPer100g: kcal,
            proteinsPer100g: p,
            carbsPer100g: c,
            fatsPer100g: l
        )
        do {
            try await repository.createFood(food)
            return food
        } catch {
            state.errorMessage = error.localizedDescription
            return nil
        }
    }

    private static func number(from text: String, emptyMeansZero: Bool) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { return emptyMeansZero ? 0 : nil }
        guard let value = Double(trimmed.replacingOccurrences(of: ",", with: ".")), value >= 0 else { return nil }
        return value
    }
}
