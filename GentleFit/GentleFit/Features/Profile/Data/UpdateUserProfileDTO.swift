//
//  UpdateUserProfileDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Foundation

enum UserGender: String, Codable, CaseIterable, Identifiable {
    case male
    case female
    case other

    var id: Self { self }

    var label: String {
        switch self {
        case .male:
            return "Homme"
        case .female:
            return "Femme"
        case .other:
            return "Autre"
        }
    }
}

struct UpdateUserProfileDTO: Encodable {
    let firstName: String?
    let lastName: String?
    let email: String?
    let password: String?
    let height: Int?
    let gender: UserGender?
    let healthGoalID: UUID?
    let dietaryPreferences: [UUID]
}
