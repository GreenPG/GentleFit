//
//  UpdateUserProfileDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Vapor

struct UpdateUserProfileDTO: Content {
    enum Gender: String, Content {
        case male
        case female
        case other
    }

    let lastName: String?
    let firstName: String?
    let email: String?
    let password: String?
    let height: Int?
    let gender: Gender?
    let healthGoalID: UUID?
    let dietaryPreferences: [UUID]?
}
