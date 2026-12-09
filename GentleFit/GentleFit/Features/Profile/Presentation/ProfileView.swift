//
//  ProfileView.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import SwiftUI

struct ProfileView: View {

    @State var viewModel = ProfileViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundGradient()
                    .ignoresSafeArea()

                if viewModel.state.isLoading && viewModel.state.profile == nil {
                    ProgressView()
                        .controlSize(.extraLarge)
                } else if let profile = viewModel.state.profile {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Picker("Section", selection: $viewModel.state.selectedSegment) {
                                ForEach(ProfileSegment.allCases) { segment in
                                    Text(segment.label)
                                        .tag(segment)
                                }
                            }
                            .pickerStyle(.segmented)

                            switch viewModel.state.selectedSegment {
                            case .informations:
                                ProfileInformationsContent(profile: profile)
                            case .objectifs:
                                ContentUnavailableView(
                                    "Objectifs",
                                    systemImage: "target",
                                    description: Text("Vos objectifs détaillés apparaîtront ici.")
                                )
                                .padding(.top, 40)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }
                    .refreshable {
                        await viewModel.fetchProfile()
                    }
                } else if let errorMessage = viewModel.state.errorMessage {
                    ContentUnavailableView {
                        Label("Impossible de charger le profil", systemImage: "person.crop.circle.badge.exclamationmark")
                    } description: {
                        Text(errorMessage)
                    } actions: {
                        Button("Réessayer") {
                            Task {
                                await viewModel.fetchProfile()
                            }
                        }
                        .buttonStyle(.glassProminent)
                    }
                }
            }
            .navigationTitle("Profile")
            .toolbarTitleDisplayMode(.inlineLarge)
            .toolbar {
                ToolbarItemGroup {
                    Button("Poids", systemImage: "scalemass") {
                        viewModel.state.isWeightSheetPresented = true
                    }
                    .disabled(viewModel.state.profile == nil)
                    Button("Modifier", systemImage: "square.and.pencil") {
                        viewModel.state.isEditProfileSheetPresented = true
                    }
                    .disabled(viewModel.state.profile == nil)
                }
            }
            .sheet(isPresented: $viewModel.state.isWeightSheetPresented) {
                NavigationStack {
                    ContentUnavailableView(
                        "Suivi du poids",
                        systemImage: "scalemass",
                        description: Text("La mise à jour du poids sera disponible prochainement.")
                    )
                    .navigationTitle("Poids")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Fermer", systemImage: "xmark") {
                                viewModel.state.isWeightSheetPresented = false
                            }
                        }
                    }
                }
                .presentationDetents([.medium])
            }
            .sheet(isPresented: $viewModel.state.isEditProfileSheetPresented, onDismiss: {
                Task { await viewModel.fetchProfile() }
            }) {
                if let profile = viewModel.state.profile {
                    EditProfileSheetView(profile: profile)
                }
            }
            .task {
                if viewModel.state.profile == nil {
                    await viewModel.fetchProfile()
                }
            }
        }
    }
}

#Preview {
    ProfileView()
        .preferredColorScheme(.dark)
}
