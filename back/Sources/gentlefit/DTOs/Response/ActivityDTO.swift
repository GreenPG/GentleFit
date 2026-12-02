//
//  ActivityDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 02/12/2026.
//

import Foundation
import Vapor

struct ActivityDTO: Content {
    let id: UUID?
    let userID: UUID
    let activitySubTypeID: UUID
    var activityName: String
    var durationInSeconds: Int
    var caloriesBurned: Int
    var activityDate: Date
}
