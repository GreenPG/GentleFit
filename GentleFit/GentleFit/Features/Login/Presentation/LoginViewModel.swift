//
//  LoginViewModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Foundation

@Observable
final class LoginViewModel {
    var state = LoginUIState()
    var authManager = AuthManager.shared

    func checkEmail() {
        guard !state.email.isEmpty else {
            state.isEmailValid = false
            return
        }
        guard let emailRegex = try? Regex("[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}") else {
            return
        }
        guard state.email.contains(emailRegex) else {
            state.isEmailValid = false
            return
        }
        state.isEmailValid = true
    }

    func checkPassword() {
        guard !state.password.isEmpty else {
            state.isPasswordValid = false
            return
        }
        guard state.password.count >= 8 else {
            state.isPasswordValid = false
            return
        }
        state.isPasswordValid = true
    }

    func submitLogin() async  {
        state.loginErrorMessage = ""
        state.hasLoginFailed = false
        checkEmail()
        checkPassword()
//        guard !state.isLoginDisabled else {
//            return
//        }

        do {
            try await authManager.login(email: state.email, password: state.password)
        } catch HTTPError.notFound(let reason) {
            state.hasLoginFailed = true
            state.loginErrorMessage = reason
        } catch {
            state.hasLoginFailed = true
            state.loginErrorMessage = error.localizedDescription
        }
    }
}
