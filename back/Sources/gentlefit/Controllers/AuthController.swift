//
//  AuthController.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Fluent
import Vapor
import JWT

struct AuthController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let auth = routes.grouped("auth")

        auth.post("register", use: create)
        auth.post("login", use: login)
    }

    func create(req: Request) async throws -> Response {
        var newUser = try req.content.decode(RegisterDTO.self)
        guard newUser.password.count >= 8 else {
            throw Abort(.badRequest, reason: "Wrong password")
        }
        let emailRegex = try Regex("[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}")
        guard newUser.email.contains(emailRegex) else {
            throw Abort(.badRequest, reason: "Wrong email")
        }

        if let _ = try await UserModel
            .query(on: req.db)
            .filter(\.$email == newUser.email)
            .first() {
            throw Abort(.conflict, reason: "Email already used")
        }
        newUser.password = try Bcrypt.hash(newUser.password)
        let userToSave = newUser.toModel()
        try await userToSave.save(on: req.db)
        return try await userToSave.toNewUserDTO().encodeResponse(status: .created, for: req)
    }

    func login(req: Request) async throws -> AuthDTO {
        let loginDTO = try req.content.decode(LoginDTO.self)

        guard let user = try await UserModel
            .query(on: req.db)
            .filter(\.$email == loginDTO.email)
            .with(\.$weightEntries)
            .with(\.$healthObjective)
            .with(\.$foodPreferences)
            .first() else {
            throw Abort(.unauthorized, reason: "Wrong email")
        }

        guard try Bcrypt.verify(loginDTO.password , created: user.password) else {
            throw Abort(.unauthorized, reason: "Wrong password")
        }

        guard let jwtKey = Environment.get("JWT_KEY") else {
            throw Abort(.internalServerError, reason: "JWT key not found")
        }
        let payload = UserPayload(id: user.id!)
        let signer = JWTSigner.hs256(key: jwtKey)
        let jwToken = try signer.sign(payload)

        return try AuthDTO(
            token: jwToken,
            user: user.toDTO()
        )
    }
}
