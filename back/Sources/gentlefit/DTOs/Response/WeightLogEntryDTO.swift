//
//  WeightLogEntryDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Vapor

struct WeightLogEntryDTO: Content {
    let id: UUID?
    let weight: Double
    let loggedAt: Date?
}
