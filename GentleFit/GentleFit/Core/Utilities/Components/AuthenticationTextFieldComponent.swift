//
//  AuthenticationTextField.swift
//  GentleFit
//
//  Created by Apprenant76 on 01/12/2026.
//

import SwiftUI

struct AuthenticationTextField: View {

    @Binding var input: String
    @Binding var isInputValid: Bool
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

    var errorMessage: String {
        switch textFieldType {
        case .firstName:
            "Le prénom est requis"
        case .lastName:
            "Le nom de famille est requis"
        case .email:
            "Mauvais format d'adresse email"
        case .password:
            "Le mot de passe doit faire au moins 8 caractères"
        }
    }

    var keyboardType: UIKeyboardType {
        switch textFieldType {
        case .email:
            .emailAddress
        default:
            .default
        }
    }

    var body: some View {
        VStack {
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
                    .keyboardType(keyboardType)
                    .textInputAutocapitalization(.never)
                }

            }
            .padding(.horizontal, 16)
            .frame(height: 52, alignment: .topLeading)
            .background(.textFieldBackground)
            .cornerRadius(26)
            Text(isInputValid ? "" : errorMessage)
                .foregroundStyle(.red)
                .font(.caption2)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}

enum TextFieldEnum {
    case firstName
    case lastName
    case email
    case password
}

#Preview {
    AuthenticationTextField(
        input: .constant(""),
        isInputValid: .constant(false),
        textFieldType: .email
    )
}
