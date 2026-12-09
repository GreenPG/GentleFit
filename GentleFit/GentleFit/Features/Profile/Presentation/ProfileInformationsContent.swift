//
//  ProfileInformationsContent.swift
//  GentleFit
//
//  Created by Apprenant76 on 09/12/2026.
//

import SwiftUI

struct ProfileInformationsContent: View {
    let profile: ProfileModel

    var body: some View {
        VStack(spacing: 12) {
            ProfileCard {
                ProfileInfoRow(title: "Prénom", value: profile.firstName)
                ProfileCardDivider()
                ProfileInfoRow(title: "Nom", value: profile.lastName)
                ProfileCardDivider()
                ProfileInfoRow(title: "Email", value: profile.email)
            }

            ProfileCard {
                ProfileInfoRow(title: "Taille", value: profile.formattedHeight)
                ProfileCardDivider()
                ProfileInfoRow(title: "Poids", value: profile.formattedWeight)
            }

            ProfileCard {
                ProfileInfoRow(title: "Objectif santé", value: profile.healthGoal?.name ?? "—")
            }

            ProfileCard {
                ProfileInfoRow(title: "Préférences alimentaires", value: nil)
                if profile.dietaryPreferences.isEmpty {
                    ProfileCardDivider()
                    ProfileInfoRow(title: nil, value: "Aucune")
                } else {
                    ForEach(profile.dietaryPreferences, id: \.self) { preference in
                        ProfileCardDivider()
                        ProfileInfoRow(title: nil, value: preference.name)
                    }
                }
            }
        }
    }
}
