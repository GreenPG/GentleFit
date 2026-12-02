//
//  LoginUIState.swift
//  GentleFit
//
//  Created by Apprenant76 on 01/12/2026.
//

import Foundation

struct LoginUIState {

    // Input variables
    var email = ""
    var password = ""

    // Input validation flags
    var isEmailValid = true
    var isPasswordValid = true

    var loginErrorMessage = ""
    var hasLoginFailed = false
    var isLoginDisabled = false
    var isLoading = false
}
