//
//  LandingView.swift
//  GentleFit
//
//  Created by Apprenant76 on 01/12/2026.
//

import SwiftUI

struct LandingView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundGradient()
                VStack(alignment: .center, spacing: 30) {
                    Text("GentleFit")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)

                    NavigationLink("Créez un compte") {
                        SignInView()
                    }
                    .buttonStyle(.glassProminent)
                    .buttonSizing(.flexible)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .center)
                    NavigationLink("Connexion") {
                        LoginView()
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .buttonSizing(.flexible)
                    .buttonStyle(.glassProminent)
                    .foregroundColor(.accent)
                    .tint(.white)
                }
                .padding(8)
            }
            .ignoresSafeArea()
        }
    }
}

#Preview {
    LandingView()
}
