//
//  ActivityDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 03/12/2026.
//

import Foundation

struct ActivityDTO: Decodable {
    var id: UUID
    var userID: UUID
    var activitySubTypeID: UUID
    var activityName: String
    var durationInSeconds: Int
    var caloriesBurnt: Int
    var activityDate: Date
}

extension ActivityDTO {
    func toModel() -> ActivityModel {
        ActivityModel(
            id: id,
            durationInSeconds: .seconds(durationInSeconds),
            date: activityDate,
            consumedCalories: caloriesBurnt,
            activtyTypeID: activitySubTypeID,
            activityType: activityName
        )
    }
}
