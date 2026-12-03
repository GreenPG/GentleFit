//
//  ActivitiesView.swift
//  GentleFit
//
//  Created by Apprenant76 on 02/12/2026.
//

import SwiftUI



struct ActivitiesView: View {

    @State var viewModel = ActivitiesViewModel()
    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundGradient()
                if viewModel.state.isLoading {
                    ProgressView()
                        .controlSize(.extraLarge)
                } else if viewModel.state.activities.isEmpty {
                    ContentUnavailableView {
                        Label(
                            "Pas d'activités disponibles avec ces filtres",
                            systemImage: "figure.run"
                        )
                    } actions: {
                        if viewModel.hasActiveFilters {
                            Button("Réinitialiser les filtres") {
                                viewModel.resetFilters()
                            }
                            .buttonStyle(.glassProminent)
                        }
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 10) {
                            VStack(alignment: .leading, spacing: 10) {
                                ForEach(viewModel.state.activities.indices, id: \.self) { idx in
                                    ActivityRowComponent(
                                        symbolName: viewModel.state.activities[idx].activitySymbol,
                                        activityName: viewModel.state.activities[idx].activityType,
                                        calories: viewModel.state.activities[idx].consumedCalories,
                                        duration: viewModel.state.activities[idx].durationInSeconds.formatted()
                                    )
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(10)
                                    if idx < viewModel.state.activities.count - 1 {
                                        Divider()
                                    }
                                }
                            }
                            .padding(20)
                            .glassEffect(.clear.tint(.cardAccent), in: .rect(cornerRadius: 16.0))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }
                }
            }
            .ignoresSafeArea(edges: .bottom)
            .navigationTitle("Activités")
            .toolbarTitleDisplayMode(.inlineLarge)
            .toolbar {
            .task {
                await viewModel.fetchActivities()
            }
        }
    }
}

#Preview {
    ActivitiesView()
        .preferredColorScheme(.dark)
}
