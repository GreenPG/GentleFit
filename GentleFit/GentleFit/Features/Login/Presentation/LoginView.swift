//
//  LoginView.swift
//  GentleFit
//
//  Created by Apprenant76 on 01/12/2026.
//

import SwiftUI

struct LoginView: View {
    @State var viewModel = LoginViewModel()
    var body: some View {
        ZStack {
            BackgroundGradient()
            VStack {
                HStack(alignment: .center, spacing: 0) {
                    Text("GentleFit")
                        .font(
                            Font.custom("SF Pro", size: 24)
                                .weight(.bold)
                        )
                        .foregroundColor(.white)
                    Spacer()
                    Text("À VOTRE RYTHME")
                        .font(
                            Font.custom("SF Pro", size: 9)
                                .weight(.semibold)
                        )
                        .kerning(1.2)
                        .foregroundColor(.accent)
                }
//                .frame(width: .infinity)
                .padding(.horizontal, 0)
                .padding(.top, 10)
                .padding(.bottom, 0)
                VStack(alignment: .center, spacing: 0) {
                    Text("Heureux de vous retrouver")
                        .font(
                            Font.custom("SF Pro", size: 36)
                                .weight(.semibold)
                        )
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .padding(.vertical, 40)
                    VStack(alignment: .leading, spacing: 20) {
                        AuthenticationTextField(
                            input: $viewModel.state.email,
                            isInputValid: $viewModel.state.isEmailValid,
                            textFieldType: .email
                        )
                        AuthenticationTextField(
                            input: $viewModel.state.password,
                            isInputValid: $viewModel.state.isPasswordValid,
                            textFieldType: .password
                        )
                    }
                    VStack(spacing: 20) {
                        Button {
                            Task {
                                viewModel.state.isLoading = true
                                await viewModel.submitLogin()
                                viewModel.state.isLoading = false
                            }
                        } label: {
                            if viewModel.state.isLoading {
                                ProgressView()
                            } else {
                                Text("Connexion")
                            }
                        }
                        .buttonStyle(.glassProminent)
                        .buttonSizing(.flexible)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .disabled(viewModel.state.isLoginDisabled)
                        Text(viewModel.state.hasLoginFailed ? viewModel.state.loginErrorMessage : "")
                            .foregroundStyle(.red)
                            .font(.caption)
                        HStack(alignment: .top, spacing: 5) {
                            Text("Pas encore de compte ?")
                                .font(.caption)
                                .foregroundColor(.white)
                            NavigationLink("S’inscrire") {
                                SignInView()
                            }
                            .font(.caption)
                            .foregroundColor(.accent)
                        }
                        .padding(0)
                        .frame(maxWidth: .infinity, alignment: .top)
                    }
                    .padding(.top, 28)
                }
                .frame(maxHeight: .infinity)
            }
            .padding(.horizontal, 24)
            .padding(.top, 50)
            .padding(.bottom, 28)
        }
        .navigationBarBackButtonHidden()
        .ignoresSafeArea()
        .onChange(of: viewModel.state.email) {
            viewModel.checkEmail()
        }
        .onChange(of: viewModel.state.password) {
            viewModel.checkPassword()
        }
    }
}

#Preview {
    LoginView()
}
