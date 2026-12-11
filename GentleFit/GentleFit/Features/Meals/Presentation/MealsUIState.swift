//
//  MealsUIState.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//

import Foundation

struct MealsUIState {
    var meals: [MealModel] = []
    var expandedMealID: MealModel.ID?
    var isLoading = false
    var errorMessage: String?
    var selectedDate: Date = Date()
    var dayChangeDirection: DayChangeDirection = .forward
    var isDatePickerPresented = false
    var isAddMealSheetPresented = false
    var dailyNutrition: DailyNutrition { DailyNutrition(meals: meals) }

}

enum DayChangeDirection {
    case forward
    case backward
}
