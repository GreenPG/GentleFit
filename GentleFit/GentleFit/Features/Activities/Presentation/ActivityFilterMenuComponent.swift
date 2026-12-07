//
//  ActivityFilterMenuComponent.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import SwiftUI

struct ActivityFilterMenuComponent: View {
    @Environment(ActivitiesViewModel.self) var activitiesVM
    var body: some View {
        @Bindable var activitiesVM = activitiesVM
        Menu {
            Menu {
                Button {
                    activitiesVM.state.selectedActivityTypeID = nil
                } label: {
                    if activitiesVM.state.selectedActivityTypeID == nil {
                        Label("Tous les types", systemImage: "checkmark")
                    } else {
                        Text("Tous les types")
                    }
                }
                ForEach(activitiesVM.availableActivityTypes) { type in
                    Button {
                        activitiesVM.state.selectedActivityTypeID = type.id
                    } label: {
                        if activitiesVM.state.selectedActivityTypeID == type.id {
                            Label(type.name.capitalized, systemImage: "checkmark")
                        } else {
                            Text(type.name.capitalized)
                        }
                    }
                }
            } label: {
                Label(
                    activitiesVM.selectedActivityTypeName?.capitalized ?? "Type d'activité",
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
                    if case .custom(let start, let end) = activitiesVM.state.dateFilter {
                        activitiesVM.state.customStartDate = start
                        activitiesVM.state.customEndDate = end
                    }
                    activitiesVM.state.isCustomDateSheetPresented = true
                } label: {
                    if case .custom = activitiesVM.state.dateFilter {
                        Label("Période personnalisée...", systemImage: "checkmark")
                    } else {
                        Text("Période personnalisée...")
                    }
                }
            } label: {
                Label(activitiesVM.state.dateFilter.label, systemImage: "calendar")
            }

            Menu {
                Picker("Durée", selection: $activitiesVM.state.durationFilter) {
                    ForEach(ActivityDurationFilter.allCases) { duration in
                        Text(duration.label).tag(duration)
                    }
                }
            } label: {
                Label(activitiesVM.state.durationFilter.label, systemImage: "clock")
            }

            if activitiesVM.hasActiveFilters {
                Divider()
                Button("Réinitialiser les filtres", systemImage: "arrow.counterclockwise", role: .destructive) {
                    activitiesVM.resetFilters()
                }
            }
        } label: {
            Label(
                "Filtrer",
                systemImage: activitiesVM.hasActiveFilters
                ? "line.3.horizontal.decrease.circle.fill"
                : "line.3.horizontal.decrease"
            )
        }
    }

    @ViewBuilder
    private func datePresetButton(_ title: String, filter: ActivityDateFilter) -> some View {
        Button {
            activitiesVM.state.dateFilter = filter
        } label: {
            if activitiesVM.state.dateFilter == filter {
                Label(title, systemImage: "checkmark")
            } else {
                Text(title)
            }
        }
    }
}
