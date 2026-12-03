//
//  ActivityModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 03/12/2026.
//

import Foundation


struct ActivityModel: Identifiable {
    let id: UUID
    let durationInSeconds: Duration
    let date: Date
    let consumedCalories: Int
    let activtyTypeID: UUID
    let activityType: String
    var activitySymbol: String {
        switch activityType.lowercased() {
        case "cycling":
            return "figure.outdoor.cycle"
        case "running":
            return "figure.run"
        default:
            return "heart.fill"
        }
    }
}
