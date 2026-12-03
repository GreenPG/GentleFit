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

func registerActivityType(_ app: Application, name: String = "Cardio") async throws -> ActivityTypeModel {
    let activityType = ActivityTypeModel(name: name)
    try await activityType.save(on: app.db)
    return activityType
}

func registerActivitySubtype(_ app: Application, subtypeName: String = "Running", typeName: String = "Cardio") async throws -> ActivitySubtypeModel {
    let activityType = try await registerActivityType(app)
    let activitySubtype = ActivitySubtypeModel(
        name: "Running",
        activityTypeID: try activityType.requireID()
    )
    try await activitySubtype.save(on: app.db)
    return activitySubtype
}
