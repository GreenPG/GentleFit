//
//  ActivitiesViewModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 02/12/2026.
//

import Foundation


@Observable
final class ActivitiesViewModel {

    var state = ActivitiesUIState()

    private static var queryDateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }


    private static var sectionDateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter
    }

    var groupedActivities: [ActivitySection] {
        guard !state.activities.isEmpty else { return [] }

        switch state.sortOption {
        case .duration:
            return [
                ActivitySection(
                    id: "all",
                    title: nil,
                    activities: state.activities
                )
            ]
        case .date:
            return groupActivities(
                keyedBy: { Calendar.current.startOfDay(for: $0.date) },
                id: { Self.queryDateFormatter.string(from: $0) },
                title: { key, _ in Self.sectionDateFormatter.string(from: key) }
            )
        case .type:
            let sections = groupActivities(
                keyedBy: { $0.activtyTypeID },
                id: { $0.uuidString },
                title: { _, activities in activities.first?.activityType.capitalized ?? "" }
            )
            return sections.sorted { lhs, rhs in
                let comparison = (lhs.title ?? "").localizedCaseInsensitiveCompare(rhs.title ?? "")
                return state.sortOrder == .ascending
                    ? comparison == .orderedAscending
                    : comparison == .orderedDescending
            }
        }
    }

    private func groupActivities<Key: Hashable>(
        keyedBy keySelector: (ActivityModel) -> Key,
        id idSelector: (Key) -> String,
        title titleSelector: (Key, [ActivityModel]) -> String
    ) -> [ActivitySection] {
        var orderedKeys: [Key] = []
        var grouped: [Key: [ActivityModel]] = [:]

        for activity in state.activities {
            let key = keySelector(activity)
            if grouped[key] == nil {
                orderedKeys.append(key)
            }
            grouped[key, default: []].append(activity)
        }

        return orderedKeys.compactMap { key in
            guard let activities = grouped[key] else { return nil }
            return ActivitySection(
                id: idSelector(key),
                title: titleSelector(key, activities),
                activities: activities
            )
        }
    }

    var availableActivityTypes: [ActivityTypeOption] {
        state.availableActivityTypes
    }

    var selectedActivityTypeName: String? {
        guard let id = state.selectedActivityTypeID else { return nil }
        return state.availableActivityTypes.first(where: { $0.id == id })?.name
    }

    var hasActiveFilters: Bool {
        state.selectedActivityTypeID != nil
            || state.dateFilter != .all
            || state.durationFilter != .all
    }

    var queryParameters: [String: String] {
        var params: [String: String] = [
            "sortBy": state.sortOption.rawValue,
            "order": state.sortOrder.rawValue
        ]

        if let activitySubTypeID = state.selectedActivityTypeID {
            params["activitySubTypeID"] = activitySubTypeID.uuidString
        }

        if let minDuration = state.durationFilter.minDurationMinutes {
            params["minDuration"] = String(minDuration)
        }

        let (startDate, endDate) = dateRange(for: state.dateFilter)
        if let startDate {
            params["startDate"] = Self.queryDateFormatter.string(from: startDate)
        }
        if let endDate {
            params["endDate"] = Self.queryDateFormatter.string(from: endDate)
        }

        return params
    }

    func fetchActivities() async {
        state.isLoading = true
        defer { state.isLoading = false }
        do {
            let data = try await WebService.shared.apiCall(
                url: "\(WebService.url)/activities",
                method: .get,
                queryParams: queryParameters,
                responseType: [ActivityDTO].self,
                token: KeychainManager.get("jwttoken")
            )
            state.activities = data.map { $0.toModel() }
        } catch is CancellationError {
            return
        } catch let urlError as URLError where urlError.code == .cancelled {
            return
        } catch {
            print(error)
        }
    }

    func fetchActivitySubTypes() async {
        do {
            let data = try await WebService.shared.apiCall(
                url: "\(WebService.url)/activities/subtypes",
                method: .get,
                responseType: [ActivitySubTypeDTO].self,
                token: KeychainManager.get("jwttoken")
            )
            state.availableActivityTypes = data
                .map { $0.toOption() }
                .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        } catch is CancellationError {
            return
        } catch let urlError as URLError where urlError.code == .cancelled {
            return
        } catch {
            print(error)
        }
    }

    func resetFilters() {
        state.selectedActivityTypeID = nil
        state.dateFilter = .all
        state.durationFilter = .all
    }

    private func dateRange(for filter: ActivityDateFilter) -> (Date?, Date?) {
        let calendar = Calendar.current
        let now = Date()

        switch filter {
        case .all:
            return (nil, nil)
        case .today:
            return (now, now)
        case .last7Days:
            let start = calendar.date(byAdding: .day, value: -7, to: now)
            return (start, now)
        case .last30Days:
            let start = calendar.date(byAdding: .day, value: -30, to: now)
            return (start, now)
        case .thisMonth:
            let components = calendar.dateComponents([.year, .month], from: now)
            let start = calendar.date(from: components)
            return (start, now)
        case .custom(let start, let end):
            return (min(start, end), max(start, end))
        }
    }

}
