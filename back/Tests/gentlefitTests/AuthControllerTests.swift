//
//  AuthControllerTests.swift
//  gentlefit
//
//  Created by Apprenant76 on 01/12/2026.
//

@testable import gentlefit
import VaporTesting
import Testing
import Fluent

@Suite("UserController tests", .serialized)
struct UserControllerTests {
    private func withApp(_ test: (Application) async throws -> ()) async throws {
        setenv("JWT_KEY", "test-secret-key", 1)
        let app = try await Application.make(.testing)
        do {
            try await configure(app)
            try await app.autoMigrate()
            try await test(app)
            try await app.autoRevert()
        } catch {
            try? await app.autoRevert()
            try await app.asyncShutdown()
            throw error
        }
        try await app.asyncShutdown()
    }

    @Test("POST /auth/register returns OK")
    func testRegisterUserReturnsOK() async throws {
        try await withApp { app in
            try await app.testing().test(
                .POST,
                "/auth/register",
                beforeRequest: { req in
                    try req.content.encode(
                        RegisterDTO(
                            firstName: "Camille",
                            lastName: "Dupont",
                            email: "camille@example.com",
                            password: "password"
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .created)
                    let user = try res.content.decode(NewUserDTO.self)
                    #expect(user.id != nil)
                    #expect(user.firstName == "Camille")
                    #expect(user.lastName == "Dupont")
                    #expect(user.email == "camille@example.com")
                }
            )
        }
    }

    @Test("POST /auth/register with password too short returns BadRequest")
    func testRegisterUserWithTooShortPasswordReturnsBadRequest() async throws {
        try await withApp { app in
            try await app.testing().test(
                .POST,
                "/auth/register",
                beforeRequest: { req in
                    try req.content.encode(
                        RegisterDTO(
                            firstName: "Camille",
                            lastName: "Dupont",
                            email: "camille@example.com",
                            password: "short"
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("POST /auth/register with malformed email returns BadRequest")
    func testRegisterUserWithMalformedEmailReturnsBadRequest() async throws {
        try await withApp { app in
            try await app.testing().test(
                .POST,
                "/auth/register",
                beforeRequest: { req in
                    try req.content.encode(
                        RegisterDTO(
                            firstName: "Camille",
                            lastName: "Dupont",
                            email: "not_an_email",
                            password: "password"
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("POST /auth/register with empty first name returns BadRequest")
    func testRegisterUserWithEmptyFirstNameReturnsBadRequest() async throws {
        try await withApp { app in
            try await app.testing().test(
                .POST,
                "/auth/register",
                beforeRequest: { req in
                    try req.content.encode(
                        RegisterDTO(
                            firstName: "",
                            lastName: "Dupont",
                            email: "not_an_email",
                            password: "password"
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("POST /auth/register with empty last name returns BadRequest")
    func testRegisterUserWithEmptyLastNameReturnsBadRequest() async throws {
        try await withApp { app in
            try await app.testing().test(
                .POST,
                "/auth/register",
                beforeRequest: { req in
                    try req.content.encode(
                        RegisterDTO(
                            firstName: "Camille",
                            lastName: "",
                            email: "not_an_email",
                            password: "password"
                        )
                    )
                },
                afterResponse: { res async throws in
                    #expect(res.status == .badRequest)
                }
            )
        }
    }

    @Test("POST /auth/register with already used email returns Conflict")
    func testRegiserUserEmailAlreadyUsedRetunrsConflict() async throws {
        try await withApp { app in
            let _ = try await registerUser(app)

            try await app.testing().test(
                .POST,
                "auth/register",
                beforeRequest: { req in
                    try req.content
                        .encode(RegisterDTO(
                            firstName: "Camille",
                            lastName: "Dupont",
                            email: "camille@example.com",
                            password: "password"
                        ))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .conflict)
                }
            )
        }
    }

    @Test("POST /auth/login returns OK")
    func testLoginRetursnOK() async throws {
        try await withApp { app in
            let _ = try await registerUser(app)

            try await app.testing().test(
                .POST,
                "auth/login",
                beforeRequest: { req in
                    try req.content.encode(LoginDTO(email: "camille@example.com", password: "password"))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .ok)
                    let auth = try res.content.decode(AuthDTO.self)
                    #expect(auth.user.id != nil)
                    #expect(auth.user.email == "camille@example.com")
                    #expect(!auth.token.isEmpty)
                }
            )
        }
    }

    @Test("POST /auth/login with wrong email returns Unauthorized")
    func testLoginWithWrongEmailRetursUnauthorized() async throws {
        try await withApp { app in
            let _ = try await registerUser(app)

            try await app.testing().test(
                .POST,
                "auth/login",
                beforeRequest: { req in
                    try req.content.encode(LoginDTO(
                        email: "wrong@example.com", password: "password"))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }

    @Test("POST /auth/login with wrong password returns Unauthorized")
    func testLoginWithWrongPasswordRetursUnauthorized() async throws {
        try await withApp { app in
            let _ = try await registerUser(app)

            try await app.testing().test(
                .POST,
                "auth/login",
                beforeRequest: { req in
                    try req.content.encode(LoginDTO(
                        email: "camille@example.com", password: "wrong_password"))
                },
                afterResponse: { res async throws in
                    #expect(res.status == .unauthorized)
                }
            )
        }
    }
}
