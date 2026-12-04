//
//  AddActivityViewModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 06/12/2026.
//

import Foundation

@Observable
final class AddActivityViewModel {
    var state = AddActivitySheetUIState()

    func submitActivity() async {
        do {
            guard let activityType = state.selectedActivity else {
                return
            }
            let newActivity = CreateActivityDTO(
                activitySubTypeID: activityType.id,
                durationSeconds: getDuration(),
                caloriesBurnt: state.selectedCalories,
                activityDate: getActivityDate().ISO8601Format()
            )

            let _ = try await WebService.shared.apiCall(
                url: "\(WebService.url)/activities",
                method: .post,
                responseType: ActivityDTO.self,
                body: newActivity,
                token: KeychainManager.get("jwttoken")
            )
        } catch {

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
            state.activityTypes = data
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

    func getDuration() -> Int {
        return state.selectedHours * 60 + state.selectedMinutes
    }

    func getActivityDate() -> Date {
        return state.activityDate
    }

    func togglePicker(pickerValue: ActivePicker) {
        if state.activePicker == pickerValue {
            state.activePicker = .none
        } else {
            state.activePicker = pickerValue
        }
    }
}
