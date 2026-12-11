//
//  ProfileDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Foundation

struct HealthGoalDTO: Decodable, Hashable, Identifiable {
    let id: UUID
    let name: String
}

struct DietaryPreferenceDTO: Decodable, Hashable, Identifiable {
    let id: UUID
    let name: String
}

struct ProfileDTO: Decodable {
    let id: UUID?
    let firstName: String
    let lastName: String
    let email: String
    let height: Int?
    let weight: Double?
    let gender: String?
    let healthGoal: HealthGoalDTO?
    let dietaryPreferences: [DietaryPreferenceDTO]
}

extension ProfileDTO {
    func toModel() -> ProfileModel {
        ProfileModel(
            id: id ?? UUID(),
            firstName: firstName,
            lastName: lastName,
            email: email,
            heightCm: height,
            weightKg: weight,
            gender: UserGender(rawValue: gender ?? "") ?? nil,
            healthGoal: healthGoal,
            dietaryPreferences: dietaryPreferences
        )
    }
}
