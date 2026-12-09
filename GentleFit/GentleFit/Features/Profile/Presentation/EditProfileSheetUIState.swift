//
//  EditProfileSheetUIState.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Foundation

enum EditProfileActivePicker {
    case height
    case gender
    case healthGoal
    case dietaryPreference
    case none
}

struct EditProfileSheetUIState {
    var firstName: String = ""
    var lastName: String = ""
    var email: String = ""
    var password: String = ""
    var heightCm: Int = 0
    var gender: UserGender?
    var healthGoal: HealthGoalDTO?
    var dietaryPreferences: [DietaryPreferenceDTO] = []
    var activePicker: EditProfileActivePicker = .none
    var isSubmitting: Bool = false
    var isLoading: Bool = false
    var errorMessage: String? = nil

    let heights = 100...250
    var availableHealthObjectives: [HealthGoalDTO] = []
    var availableDietaryPreferences: [DietaryPreferenceDTO] = []
}
