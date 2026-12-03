//
//  ActivitiesUIState.swift
//  GentleFit
//
//  Created by Apprenant76 on 02/12/2026.
//

import Foundation

enum ActivitySortOption: String, CaseIterable, Identifiable {
    case date
    case type
    case duration

    var id: Self { self }

    var label: String {
        switch self {
        case .date:
            return "Date"
        case .type:
            return "Type"
        case .duration:
            return "Durée"
        }
    }
}

enum ActivitySortOrder: String, CaseIterable, Identifiable {
    case ascending = "asc"
    case descending = "desc"

    var id: Self { self }

    var label: String {
        switch self {
        case .ascending:
            return "Croissant"
        case .descending:
            return "Décroissant"
        }
    }

    var systemImage: String {
        switch self {
        case .ascending:
            return "arrow.up"
        case .descending:
            return "arrow.down"
        }
    }
}

enum ActivityDateFilter: Equatable, Hashable {
    case all
    case today
    case last7Days
    case last30Days
    case thisMonth
    case custom(start: Date, end: Date)

    var label: String {
        switch self {
        case .all:
            return "Toutes les dates"
        case .today:
            return "Aujourd'hui"
        case .last7Days:
            return "7 derniers jours"
        case .last30Days:
            return "30 derniers jours"
        case .thisMonth:
            return "Ce mois-ci"
        case .custom(let start, let end):
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .none
            return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
        }
    }
}

enum ActivityDurationFilter: String, CaseIterable, Identifiable {
    case all
    case min15
    case min30
    case min60
    case min90

    var id: Self { self }

    var label: String {
        switch self {
        case .all:
            return "Toutes les durées"
        case .min15:
            return "15 min et +"
        case .min30:
            return "30 min et +"
        case .min60:
            return "1 h et +"
        case .min90:
            return "1 h 30 et +"
        }
    }

    var minDurationMinutes: Int? {
        switch self {
        case .all:
            return nil
        case .min15:
            return 15 * 60
        case .min30:
            return 30 * 60
        case .min60:
            return 60 * 60
        case .min90:
            return 90 * 60
        }
    }
}

struct ActivityTypeOption: Identifiable, Hashable {
    let id: UUID
    let name: String
}

struct ActivitySection: Identifiable {
    let id: String
    let title: String?
    let activities: [ActivityModel]
}

struct ActivitiesUIState {
    var activities: [ActivityModel] = []
    var sortOption: ActivitySortOption = .date
    var sortOrder: ActivitySortOrder = .descending
    var selectedActivityTypeID: UUID? = nil
    var dateFilter: ActivityDateFilter = .all
    var durationFilter: ActivityDurationFilter = .all
    var isLoading = false
    var isCustomDateSheetPresented = false
    var customStartDate = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
    var customEndDate = Date()
}
