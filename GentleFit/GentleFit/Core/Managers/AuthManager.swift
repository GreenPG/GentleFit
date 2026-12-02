//
//  AuthManager.swift
//  GentleFit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Foundation

enum LogStatus {
    case loggedIn
    case disconnected
    case unknown
}

@Observable
final class AuthManager {


    let defaults = UserDefaults()
    var isLoggedIn: LogStatus = .disconnected

    static let shared = AuthManager()

    func login(email: String, password: String) async throws {
        let response = try await WebService.shared
            .apiCall(
                url: "\(WebService.url)/auth/login",
                method: .post,
                responseType: AuthDTO.self,
                body: LoginDTO(email: email, password: password)
            )
        KeychainManager.set(response.token, forKey: "jwttoken")
        isLoggedIn = .loggedIn
    }

    func signin(firstName: String, lastName: String, email: String, password: String) async throws {
        let _ = try await WebService.shared.apiCall(
            url: "\(WebService.url)/auth/register",
            method: .post,
            responseType: UserDTO.self,
            body: SignInDTO(
                firstName: firstName,
                lastName: lastName,
                email: email,
                password: password
            )
        )
    }
}
