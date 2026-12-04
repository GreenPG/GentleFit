//
//  CreateActivityDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 04/12/2026.
//

import Vapor

struct CreateActivityDTO: Content {
    var activitySubTypeID: UUID
    var durationSeconds: Int
    var caloriesBurnt: Int
    var activityDate: Date
}

extension CreateActivityDTO {
    func toModel() -> ActivityModel {
        ActivityModel(
            duration: durationSeconds,
            consumedCalories: caloriesBurnt,
            date: activityDate,
            activitySubtypeID: activitySubTypeID,
        )
    }
}
