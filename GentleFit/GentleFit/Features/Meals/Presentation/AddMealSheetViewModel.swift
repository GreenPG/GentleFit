//
//  AddMealSheetViewModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Foundation

@Observable
final class AddMealSheetViewModel {
    var state = AddMealSheetUIState()
    var repository = MealRepository()

    func activateSearch() { state.isSearchActive = true }

    func deactivateSearch() {
        state.isSearchActive = false
        state.searchText = ""
        state.searchResults = []
    }

    func search() async {
        guard state.isSearchActive else {
            state.searchResults = []
            return
        }
        do {
            state.searchResults = try await repository.searchFoods(
                matching: state.searchText.isEmpty ? nil : state.searchText.trimmingCharacters(in: .whitespaces)
            )
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }

    func select(_ food: FoodItemModel) { state.activeSheet = .addFood(food) }

    func edit(_ food: FoodModel) { state.activeSheet = .editFood(food) }

    func addFood(_ food: FoodModel, quantity: Int) {
        state.selectedFoods.append(food.asNewEntry(quantityInGrams: quantity))
        state.activeSheet = nil
        deactivateSearch()
    }

    func updateQuantity(of food: FoodModel, to quantity: Int) {
        guard let index = state.selectedFoods.firstIndex(where: { $0.id == food.id }) else { return }
        state.selectedFoods[index] = state.selectedFoods[index].withQuantity(quantity)
        state.activeSheet = nil
    }

    func remove(_ food: any FoodProtocol) {
        state.selectedFoods.removeAll { $0.id == food.id }
    }

    func didTapCreateFood() { state.activeSheet = .createFood }

    func didCreateFood(_ food: FoodItemModel) {
        state.activeSheet = nil
        state.isSearchActive = true
        state.searchText = food.name
    }

    func save() async -> Bool {
        guard let mealType = state.mealType, state.canSave else { return false }
        state.isSaving = true
        state.errorMessage = nil
        defer { state.isSaving = false }
        do {
            try await repository
                .addMeal(
                    CreateMealDTO(
                        mealType: mealType.rawValue,
                        mealDate: state.date.ISO8601Format(),
                        foods: state.selectedFoods.map( {$0.toDTO()})
                    )
                )
            return true
        } catch {
            state.errorMessage = error.localizedDescription
            return false
        }
    }
}

