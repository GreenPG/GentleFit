//
//  SigninViewModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Foundation

struct SigninUIState {
    // input variable
    var firstName = ""
    var lastName = ""
    var email = ""
    var password = ""

    // Valid input flags
    var isFirstNameValid = true
    var isLastNameValid = true
    var isEmailValid = true
    var isPasswordValid = true

    // Signin
    var hasSignInSucceed = false
    var isSigninButtonDisabled = false
    var signinErrorMessage = ""
    var isLoading = false
}
