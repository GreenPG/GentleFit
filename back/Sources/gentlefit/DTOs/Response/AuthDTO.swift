//
//  AuthDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Vapor

struct AuthDTO: Content {
    let token: String
    let user: UserDTO
}
