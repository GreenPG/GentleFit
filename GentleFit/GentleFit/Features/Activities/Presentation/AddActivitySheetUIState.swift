//
//  AddActivitySheetUIState.swift
//  GentleFit
//
//  Created by Apprenant76 on 06/12/2026.
//

import Foundation

struct AddActivitySheetUIState {
    var activityTypes: [ActivityTypeOption] = []
    var selectedActivity: ActivityTypeOption?
    var selectedHours: Int = 1
    var selectedMinutes: Int = 20
    var selectedCalories = 0
    var hours = (0...100)
    var minutes = (0...59)
    var calories = (0...5000)
    var activityTime: Date = Date()
    var activityDate: Date = Date()
    var activePicker: ActivePicker = .none
    var durationString: String {
        return selectedHours > 0
        ? "\(selectedHours)h\(selectedMinutes)min"
        : "\(selectedMinutes)min"

    }
    var formattedDateBadge: String {
        if Calendar.current.isDateInToday(activityDate) {
            return "Today"
        } else if Calendar.current.isDateInYesterday(activityDate) {
            return ("Yesterday")
        }
        return activityDate.formatted(.dateTime.day().month(.abbreviated))
    }
    var formattedTimeBadge: String {
        activityTime.formatted(.dateTime.hour().minute())
    }
}
