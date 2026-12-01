//
//  AuthenticationTextField.swift
//  GentleFit
//
//  Created by Apprenant76 on 01/12/2026.
//

import SwiftUI

struct AuthenticationTextField: View {

    @Binding var input: String
    var textFieldType: TextFieldEnum

    var symbol: String {
        switch textFieldType {
        case .firstName,
                .lastName:
            "person.fill"
        case .email:
            "mail.fill"
        case .password:
            "lock.fill"
        }
    }

    var placeholder: String {
        switch textFieldType {
        case .firstName:
            "Entrez votre prénom"
        case .lastName:
            "Entrez votre nom de famille"
        case .email:
            "Entrez votre email"
        case .password:
            "Entrez votre mot de passe"
        }

    }

    var body: some View {
        HStack(alignment: .center) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(.accent)
            if textFieldType == .password {
                SecureField(
                    "",
                    text: $input,
                    prompt: Text(placeholder).foregroundStyle(.textFieldPlaceholder)
                )
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            } else {
                TextField(
                    "Entrez votre prénom",
                    text: $input,
                    prompt: Text(placeholder)
                        .foregroundStyle(.textFieldPlaceholder)
                )
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }

        }
        .padding(.horizontal, 16)
        .frame(height: 52, alignment: .topLeading)
        .background(.textFieldBackground)
        .cornerRadius(26)
    }
}

enum TextFieldEnum {
    case firstName
    case lastName
    case email
    case password
}
