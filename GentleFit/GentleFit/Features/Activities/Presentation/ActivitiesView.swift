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
                    sortMenu
                    filterMenu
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
                AddActivitySheet()
            }
            .task {
                await viewModel.fetchActivitySubTypes()
            }
            .task(id: viewModel.queryParameters) {
                await viewModel.fetchActivities()
            }
        }
    }

    private var sortMenu: some View {
        Menu {
            Picker("Sort by", selection: $viewModel.state.sortOption) {
                ForEach(ActivitySortOption.allCases) { option in
                    Text(option.label).tag(option)
                }
            }

            Picker("Order", selection: $viewModel.state.sortOrder) {
                ForEach(ActivitySortOrder.allCases) { order in
                    Label(order.label, systemImage: order.systemImage)
                        .tag(order)
                }
            }
        } label: {
            Label("Trier", systemImage: "arrow.up.arrow.down")
        }
    }

    private var filterMenu: some View {
        Menu {
            Menu {
                Button {
                    viewModel.state.selectedActivityTypeID = nil
                } label: {
                    if viewModel.state.selectedActivityTypeID == nil {
                        Label("Tous les types", systemImage: "checkmark")
                    } else {
                        Text("Tous les types")
                    }
                }
                ForEach(viewModel.availableActivityTypes) { type in
                    Button {
                        viewModel.state.selectedActivityTypeID = type.id
                    } label: {
                        if viewModel.state.selectedActivityTypeID == type.id {
                            Label(type.name.capitalized, systemImage: "checkmark")
                        } else {
                            Text(type.name.capitalized)
                        }
                    }
                }
            } label: {
                Label(
                    viewModel.selectedActivityTypeName?.capitalized ?? "Type d'activité",
                    systemImage: "figure.run"
                )
            }

            Menu {
                datePresetButton("Toutes les dates", filter: .all)
                datePresetButton("Aujourd'hui", filter: .today)
                datePresetButton("7 derniers jours", filter: .last7Days)
                datePresetButton("30 derniers jours", filter: .last30Days)
                datePresetButton("Ce mois-ci", filter: .thisMonth)

                Divider()

                Button {
                    if case .custom(let start, let end) = viewModel.state.dateFilter {
                        viewModel.state.customStartDate = start
                        viewModel.state.customEndDate = end
                    }
                    viewModel.state.isCustomDateSheetPresented = true
                } label: {
                    if case .custom = viewModel.state.dateFilter {
                        Label("Période personnalisée...", systemImage: "checkmark")
                    } else {
                        Text("Période personnalisée...")
                    }
                }
            } label: {
                Label(viewModel.state.dateFilter.label, systemImage: "calendar")
            }

            Menu {
                Picker("Durée", selection: $viewModel.state.durationFilter) {
                    ForEach(ActivityDurationFilter.allCases) { duration in
                        Text(duration.label).tag(duration)
                    }
                }
            } label: {
                Label(viewModel.state.durationFilter.label, systemImage: "clock")
            }

            if viewModel.hasActiveFilters {
                Divider()
                Button("Réinitialiser les filtres", systemImage: "arrow.counterclockwise", role: .destructive) {
                    viewModel.resetFilters()
                }
            }
        } label: {
            Label(
                "Filtrer",
                systemImage: viewModel.hasActiveFilters
                ? "line.3.horizontal.decrease.circle.fill"
                : "line.3.horizontal.decrease"
            )
        }
    }

    @ViewBuilder
    private func datePresetButton(_ title: String, filter: ActivityDateFilter) -> some View {
        Button {
            viewModel.state.dateFilter = filter
        } label: {
            if viewModel.state.dateFilter == filter {
                Label(title, systemImage: "checkmark")
            } else {
                Text(title)
            }
        }
    }
}

private struct CustomDateRangeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var startDate: Date
    @Binding var endDate: Date
    var onApply: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Date de début", selection: $startDate, displayedComponents: .date)
                DatePicker("Date de fin", selection: $endDate, in: startDate..., displayedComponents: .date)
            }
            .navigationTitle("Période")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Appliquer") {
                        onApply()
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct AddActivitySheet: View {
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationStack {
            VStack {
                Form {

                }
            }
            .navigationTitle("Ajouter une activité")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("", systemImage: "xmark") {
                        
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("", systemImage: "checkmark") {

                    }
                    .buttonStyle(.glassProminent)
                }
            }
        }
    }
}

#Preview {
    ActivitiesView()
        .preferredColorScheme(.dark)
}
