//
//  CreateActivityDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 06/12/2026.
//

import Foundation

struct CreateActivityDTO: Encodable {
    let activitySubTypeID: UUID
    let durationSeconds: Int
    let caloriesBurnt: Int
    let activityDate: String
}
