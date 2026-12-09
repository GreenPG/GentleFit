//
//  EditProfileSheetView.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import SwiftUI

struct EditProfileSheetView: View {
    @Environment(\.dismiss) private var dismiss
    var profile: ProfileModel
    @State private var viewModel = EditProfileViewModel()

    var body: some View {
        NavigationStack {
            VStack {
                if viewModel.state.isLoading {
                    ProgressView()
                        .controlSize(.extraLarge)
                } else {
                    Form {
                        Section {
                            HStack {
                                Label("Prénom", systemImage: "person")
                                Spacer()
                                TextField("Prénom", text: $viewModel.state.firstName)
                                    .multilineTextAlignment(.trailing)
                                    .textContentType(.givenName)
                            }

                            HStack {
                                Label("Nom", systemImage: "person.text.rectangle")
                                Spacer()
                                TextField("Nom", text: $viewModel.state.lastName)
                                    .multilineTextAlignment(.trailing)
                                    .textContentType(.familyName)
                            }

                            HStack {
                                Label("Email", systemImage: "envelope")
                                Spacer()
                                TextField("Email", text: $viewModel.state.email)
                                    .multilineTextAlignment(.trailing)
                                    .keyboardType(.emailAddress)
                                    .textContentType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                            }
                        }

                        Section {
                            HStack {
                                Label("Taille", systemImage: "ruler")
                                Spacer()
                                Button("\(viewModel.state.heightCm) cm") {
                                    withAnimation {
                                        viewModel.togglePicker(pickerValue: .height)
                                    }
                                }
                                .buttonStyle(.bordered)
                                .tint(.white)
                            }
                            if viewModel.state.activePicker == .height {
                                Picker("", selection: $viewModel.state.heightCm) {
                                    ForEach(viewModel.state.heights, id: \.self) { cm in
                                        Text("\(cm) cm")
                                            .font(.title2)
                                            .tag(cm)
                                    }
                                }
                                .pickerStyle(.wheel)
                            }

                            HStack {
                                Label("Genre", systemImage: "figure.stand")
                                Spacer()
                                Button(viewModel.state.gender?.label ?? "Non renseigné") {
                                    withAnimation {
                                        viewModel.togglePicker(pickerValue: .gender)
                                    }
                                }
                                .buttonStyle(.bordered)
                                .tint(.white)
                            }
                            if viewModel.state.activePicker == .gender {
                                Picker("", selection: $viewModel.state.gender) {
                                    Text("Non renseigné")
                                        .tag(UserGender?.none)
                                    ForEach(UserGender.allCases) { gender in
                                        Text(gender.label)
                                            .tag(Optional(gender))
                                    }
                                }
                                .pickerStyle(.wheel)
                            }
                        }

                        Section {
                            HStack {
                                Label("Objectif de santé", systemImage: "target")
                                Spacer()
                                Button(viewModel.state.healthGoal?.name ?? "Non renseigné") {
                                    withAnimation {
                                        viewModel.togglePicker(pickerValue: .healthGoal)
                                    }
                                }
                                .buttonStyle(.bordered)
                                .tint(.white)
                            }
                            if viewModel.state.activePicker == .healthGoal {
                                Picker("", selection: $viewModel.state.healthGoal) {
                                    ForEach(viewModel.state.availableHealthObjectives) { healthObjective in
                                        Text(healthObjective.name)
                                            .tag(healthObjective)
                                    }
                                }
                                .pickerStyle(.wheel)
                            }
                            HStack {
                                Label("Préférences nutritionnelles", systemImage: "fork.knife")
                                Spacer()
                                Menu("", systemImage: "pencil.line") {
                                    ForEach(viewModel.state.availableDietaryPreferences) { dietaryPreference in
                                        Button {
                                            if viewModel.isPreferenceSelected(dietaryPreference) {
                                                viewModel.removePreference(dietaryPreference)
                                            } else {
                                                viewModel.state.dietaryPreferences
                                                    .append(dietaryPreference)
                                            }
                                        } label: {
                                            Label(dietaryPreference.name, systemImage:  viewModel
                                                .isPreferenceSelected(
                                                    dietaryPreference
                                                ) ? "checkmark" : ""
                                            )
                                        }
                                    }
                                }
                                .menuActionDismissBehavior(.disabled)
                                .buttonStyle(.bordered)
                            }
                            ForEach(viewModel.state.dietaryPreferences) { dietaryPreference in
                                HStack {
                                    Text(dietaryPreference.name)
                                        .frame( alignment: .trailing)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Modifier le profil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", systemImage: "xmark") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Confirm", systemImage: "checkmark") {
                        Task {
                            await viewModel.submitProfileUpdate()
                            dismiss()
                        }
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(viewModel.isConfirmDisabled)
                }
            }
            .onAppear {
                viewModel.setProfile(profile)
            }
            .task {
                await viewModel.fetchHealthGoals()
            }
            .task {
                await viewModel.fetchDietaryPreferences()
            }
        }
    }
}

#Preview {
    EditProfileSheetView(
        profile: ProfileModel(
            id: UUID(),
            firstName: "Camille",
            lastName: "Jean",
            email: "camille@example.com",
            heightCm:  170,
            weightKg: 60.5,
            gender: .female,
            healthGoal: nil,
            dietaryPreferences: [
                DietaryPreferenceDTO(id: UUID(), name: "Vegan"),
                DietaryPreferenceDTO(id: UUID(), name: "Low FODMAPs"),
            ]
        )
    )
    .preferredColorScheme(.dark)
}
