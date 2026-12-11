//
//  MealsViewModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//

import Foundation

@Observable
final class MealsViewModel {

    var state = MealsUIState()
//    private let repository: MealsRepositoryProtocol
    var formattedDate: String {
        Self.dateFormatter.string(from: state.selectedDate).capitalized   // "Jeudi 26/11"
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.dateFormat = "EEEE dd/MM"
        return formatter
    }()

    func load() async {
        state.isLoading = true
        state.errorMessage = nil
        defer { state.isLoading = false }
        do {
//            state.meals = try await repository.fetchMeals(for: state.selectedDate)
            if let _ = state.expandedMealID {
                state.expandedMealID = state.meals.first?.id
            }
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }

    func showNextDay() { shiftDate(by: 1) }

    func showPreviousDay() { shiftDate(by: -1) }

    private func shiftDate(by days: Int) {
        guard let newDate = Calendar.current.date(byAdding: .day, value: days, to: state.selectedDate) else { return }
        state.dayChangeDirection = days > 0 ? .forward : .backward
        state.selectedDate = newDate
    }

    func isExpanded(_ meal: MealModel) -> Bool { state.expandedMealID == meal.id }

    func toggle(_ meal: MealModel) {
        state.expandedMealID = isExpanded(meal) ? nil : meal.id
    }

    func didTapCalendar() { state.isDatePickerPresented = true }

    func didTapAddMeal() {
        // TODO: présenter l'écran d'ajout de repas (navigation / coordinator)
    }
}

