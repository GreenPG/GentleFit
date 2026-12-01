//
//  UserDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Vapor

struct NewUserDTO: Content {
    let id: UUID?
    let firstName: String
    let lastName: String
    let email: String
}
