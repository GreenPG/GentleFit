//
//  RegisterDTO.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Vapor

struct RegisterDTO: Content {
    let firstName: String
    let lastName: String
    let email: String
    var password: String
}

extension RegisterDTO {
    func toModel() -> UserModel {
        UserModel(
            firstName: firstName,
            lastName: lastName,
            email: email,
            password_hash: password
        )
    }
}
