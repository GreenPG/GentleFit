//
//  AddMealSheetUIState.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import Foundation

enum AddMealSheet: Identifiable {
    case addFood(FoodItemModel)
    case editFood(FoodModel)
    case createFood

    var id: String {
        switch self {
        case .addFood(let food): "add-\(food.id)"
        case .editFood(let food): "edit-\(food.id)"
        case .createFood: "create"
        }
    }
}

struct AddMealSheetUIState {
    var mealType: MealType?
    var date: Date = Date()
    var searchText = ""
    var isSearchActive = false
    var searchResults: [FoodItemModel] = []
    var selectedFoods: [FoodModel] = []
    var isSaving = false
    var errorMessage: String?
    var activeSheet: AddMealSheet?

    var nutrition: MealNutrition { MealNutrition(foods: selectedFoods) }

    var displayedFoods: [ any FoodProtocol ] { isSearchActive ? searchResults : selectedFoods }

    var canSave: Bool { mealType != nil && !selectedFoods.isEmpty && !isSaving }

    var searchTaskID: String { "\(isSearchActive)|\(searchText)" }
}
