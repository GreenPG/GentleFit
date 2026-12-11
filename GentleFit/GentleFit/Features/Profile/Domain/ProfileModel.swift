//
//  ProfileModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Foundation

struct ProfileModel: Identifiable, Hashable {
    let id: UUID
    let firstName: String
    let lastName: String
    let email: String
    let heightCm: Int?
    let weightKg: Double?
    let gender: UserGender?
    let healthGoal: HealthGoalDTO?
    let dietaryPreferences: [DietaryPreferenceDTO]
}

extension ProfileModel {
    var formattedHeight: String {
        guard let heightCm else { return "—" }
        return "\(heightCm)cm"
    }

    var formattedWeight: String {
        guard let weightKg else { return "—" }
        if weightKg.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(weightKg))kg"
        }
        return String(format: "%.1fkg", weightKg)
    }
}
