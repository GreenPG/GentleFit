//
//  RegisterDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Vapor

struct LoginDTO: Content {
    let email: String
    let password: String
}
