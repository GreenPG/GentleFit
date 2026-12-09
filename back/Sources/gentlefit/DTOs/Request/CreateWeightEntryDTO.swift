//
//  CreateWeightEntryDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Vapor

struct CreateWeightEntryDTO: Content {
    let weight: Double
    let loggedAt: Date?
}
