//
//  ActivitySubTypeDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 03/12/2026.
//

import Vapor

struct ActivitySubTypeDTO: Content {
    var id: UUID?
    var name: String
    var activityTypeID: UUID
}
