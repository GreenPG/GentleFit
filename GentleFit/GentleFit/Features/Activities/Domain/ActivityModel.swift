//
//  ActivityModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 03/12/2026.
//

import Foundation


struct ActivityModel: Identifiable, Hashable {
    let id: UUID
    let durationInSeconds: Duration
    let date: Date
    let consumedCalories: Int
    let activtyTypeID: UUID
    let activityType: String

}

extension ActivityModel {
    var activitySymbol: String {
        switch activityType.lowercased() {
        case "cardio":
            return "heart.fill"
        case "cycling":
            return "figure.outdoor.cycle"
        case "running":
            return "figure.run"
        case "weightlifting":
            return "dumbell.fill"
        case "yoga":
            return "figure.yoga"
        default:
            return "heart.fill"
        }
    }
}
