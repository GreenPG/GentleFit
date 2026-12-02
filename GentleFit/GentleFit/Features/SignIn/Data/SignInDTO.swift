//
//  SignInDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 02/12/2026.
//

import Foundation

struct SignInDTO: Encodable {
    var firstName: String
    var lastName: String
    var email: String
    var password: String
}
