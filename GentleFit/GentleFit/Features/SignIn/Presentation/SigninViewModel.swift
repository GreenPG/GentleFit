//
//  SigninViewModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Foundation

@Observable
final class SigninViewModel {
    var state = SigninUIState()
    var authManager = AuthManager.shared

    func checkFirstName() {
        guard !state.firstName.isEmpty else {
            state.isFirstNameValid = false
            return
        }
        state.isFirstNameValid = true
    }

    func checkLastName() {
        guard !state.lastName.isEmpty else {
            state.isLastNameValid = false
            return
        }
        state.isLastNameValid = true
    }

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

    func submitSignIn() async {
        state.hasSignInSucceed = false
        do {
            try await authManager
                .signin(
                    firstName: state.firstName,
                    lastName: state.lastName, email: state.email,
                    password: state.password
                )
            state.hasSignInSucceed = true
        } catch  {
            state.hasSignInSucceed = false
            state.signinErrorMessage = error.localizedDescription
        }
    }
}
