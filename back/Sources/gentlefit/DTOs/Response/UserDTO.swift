//
//  UserDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Vapor

struct UserDTO: Content {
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
