//
//  AuthDTO.swift
//  GentleFit
//
//  Created by Apprenant76 on 02/12/2026.
//

import Foundation

struct AuthDTO: Decodable {
    var token: String
    var user: UserDTO
}
