//
//  MainView.swift
//  GentleFit
//
//  Created by Apprenant76 on 02/12/2026.
//

import SwiftUI

struct MainView: View {
    var body: some View {
        TabView{
            Tab("Activités", systemImage: "figure.run.circle") {
                ActivitiesView()
            }
            Tab("Repas", systemImage: "fork.knife.circle") {
                MealsView()
            }
            Tab("Profil", systemImage: "person.circle") {
                ProfileView()
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    MainView()
}
