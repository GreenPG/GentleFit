//
//  Helpers.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

@testable import gentlefit
import VaporTesting
import Fluent


func registerUser(
    _ app: Application,
    firstName: String = "Camille",
    lastName: String = "Dupont",
    email: String = "camille@example.com",
    password: String = "password"
) async throws -> NewUserDTO {
    var user: NewUserDTO?
    try await app.testing().test(
        .POST,
        "auth/register",
        beforeRequest:  { req in
            try req.content.encode(
                RegisterDTO(firstName: firstName, lastName: lastName, email: email, password: password)
            )
        },
        afterResponse: { res async throws in
            user = try res.content.decode(NewUserDTO.self)
        })
    guard let user else {
        throw Abort(.internalServerError)
    }
    return user
}
