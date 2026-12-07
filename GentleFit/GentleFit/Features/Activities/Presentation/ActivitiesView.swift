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
                    .ignoresSafeArea()
                if viewModel.state.isLoading {
                    ProgressView()
                        .controlSize(.extraLarge)
                } else if viewModel.state.activities.isEmpty {
                    ContentUnavailableView {
                        Label(
                            viewModel.hasActiveFilters ? "Pas d'activités disponibles avec ces filtres" : "Pas encore d'activitées enregistrées",
                            systemImage: "figure.run"
                        )
                    } actions: {
                        if viewModel.hasActiveFilters {
                            Button("Réinitialiser les filtres") {
                                viewModel.resetFilters()
                            }
                            .buttonStyle(.glassProminent)
                        } else {
                            Button {

                            } label: {
                                Label("Ajouter une activitée", systemImage: "plus")
                            }
                            .buttonStyle(.glassProminent)
                        }
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            ForEach(viewModel.groupedActivities) { section in
                                VStack(alignment: .leading, spacing: 8) {
                                    if let title = section.title {
                                        Text(title)
                                            .font(.headline)
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 4)
                                    }

                                    VStack(alignment: .leading, spacing: 10) {
                                        ForEach(Array(section.activities.enumerated()), id: \.element.id) { idx, activity in
                                            ActivityRowComponent(
                                                symbolName: activity.activitySymbol,
                                                activityName: activity.activityType,
                                                calories: activity.consumedCalories,
                                                duration: activity.durationInSeconds.formatted()
                                            )
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(10)
                                            if idx < section.activities.count - 1 {
                                                Divider()
                                            }
                                        }
                                    }
                                    .padding(20)
                                    .glassEffect(.clear.tint(.cardAccent), in: .rect(cornerRadius: 16.0))
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Activités")
            .toolbarTitleDisplayMode(.inlineLarge)
            .toolbar {
                ToolbarItemGroup {
                    ActivitySortMenuComponent(
                        sortOption: $viewModel.state.sortOption,
                        sortOrder: $viewModel.state.sortOrder
                    )
                    ActivityFilterMenuComponent()
                    Button("", systemImage: "plus") {
                        viewModel.state.isAddActivitySheetPresented.toggle()
                    }
                }
            }
            .sheet(isPresented: $viewModel.state.isCustomDateSheetPresented) {
                CustomDateRangeSheet(
                    startDate: $viewModel.state.customStartDate,
                    endDate: $viewModel.state.customEndDate
                ) {
                    viewModel.state.dateFilter = .custom(start: viewModel.state.customStartDate, end: viewModel.state.customEndDate)
                }
            }
            .sheet(isPresented: $viewModel.state.isAddActivitySheetPresented) {
                AddActivitySheetView()
            }
            .task {
                await viewModel.fetchActivitySubTypes()
            }
            .task(id: viewModel.queryParameters) {
                await viewModel.fetchActivities()
            }
            .onChange(of: viewModel.state.isAddActivitySheetPresented) {
                Task {
                    await viewModel.fetchActivities()
                }
            }
            .environment(viewModel)
        }
    }
}








#Preview {
    ActivitiesView()
        .preferredColorScheme(.dark)
}
