//
//  GentleFitApp.swift
//  GentleFit
//
//  Created by Apprenant76 on 01/12/2026.
//

import SwiftUI

@main
struct GentleFitApp: App {
    var authManager = AuthManager.shared
    var body: some Scene {
        WindowGroup {
            if authManager.isLoggedIn == .loggedIn {
                VStack {
                    Text("Hello")
                }
            } else {
                LandingView()
            }

        }
    }
}
