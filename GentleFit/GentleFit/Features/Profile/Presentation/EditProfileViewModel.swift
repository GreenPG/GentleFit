//
//  EditProfileViewModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Foundation

@Observable
final class EditProfileViewModel {
    var state = EditProfileSheetUIState()


    var isConfirmDisabled: Bool {
        let trimmedFirstName = state.firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLastName = state.lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = state.email.trimmingCharacters(in: .whitespacesAndNewlines)
        let isPasswordInvalid = !state.password.isEmpty && state.password.count < 8

        return state.isSubmitting
            || trimmedFirstName.isEmpty
            || trimmedLastName.isEmpty
            || !isValidEmail(trimmedEmail)
            || isPasswordInvalid
    }

    func setProfile(_ profile: ProfileModel) {
        state.firstName = profile.firstName
        state.lastName = profile.lastName
        state.email = profile.email
        state.heightCm = profile.heightCm ?? 0
        state.gender = profile.gender
        state.healthGoal = profile.healthGoal
        state.dietaryPreferences = profile.dietaryPreferences
    }

    func togglePicker(pickerValue: EditProfileActivePicker) {
        if state.activePicker == pickerValue {
            state.activePicker = .none
        } else {
            state.activePicker = pickerValue
        }
    }

    func submitProfileUpdate() async {
        state.isSubmitting = true
        state.errorMessage = nil
        defer { state.isSubmitting = false }

        let trimmedFirstName = state.firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLastName = state.lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = state.email.trimmingCharacters(in: .whitespacesAndNewlines)

        let body = UpdateUserProfileDTO(
            firstName: trimmedFirstName,
            lastName: trimmedLastName,
            email: trimmedEmail,
            password: state.password.isEmpty ? nil : state.password,
            height: state.heightCm,
            gender: state.gender,
            healthGoalID: state.healthGoal?.id ?? nil,
            dietaryPreferences: state.dietaryPreferences.map( {$0.id })
        )

        do {
            let _ = try await WebService.shared.apiCall(
                url: "\(WebService.url)/users/me",
                method: .put,
                responseType: ProfileDTO.self,
                body: body,
                token: KeychainManager.get("jwttoken")
            )
        } catch is CancellationError {
            return 
        } catch let urlError as URLError where urlError.code == .cancelled {
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }

    func fetchHealthGoals() async {
        do {
            state.isLoading = true
            let data = try await WebService.shared.apiCall(
                url: "\(WebService.url)/healthGoals",
                method: .get,
                responseType: [HealthGoalDTO].self,
                token: KeychainManager.get("jwttoken")
            )
            state.availableHealthObjectives = data
            state.isLoading = false
        } catch is CancellationError {
            state.isLoading = false
            return
        } catch let urlError as URLError where urlError.code == .cancelled {
            state.isLoading = false
            return
        } catch {
            state.isLoading = false
            state.errorMessage = error.localizedDescription
            return
        }
    }

    func fetchDietaryPreferences() async{
        do {
            state.isLoading = true
            let data = try await WebService.shared.apiCall(
                url: "\(WebService.url)/dietaryPreferences",
                method: .get,
                responseType: [DietaryPreferenceDTO].self,
                token: KeychainManager.get("jwttoken")
            )
            state.availableDietaryPreferences = data
            state.isLoading = false
        } catch is CancellationError {
            state.isLoading = false
            return
        } catch let urlError as URLError where urlError.code == .cancelled {
            state.isLoading = false
            return
        } catch {
            state.isLoading = false
            state.errorMessage = error.localizedDescription
            return
        }
    }

    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = /^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,64}$/
        return email.wholeMatch(of: emailRegex) != nil
    }

    func isPreferenceSelected(_ preference: DietaryPreferenceDTO) -> Bool {
        return state.dietaryPreferences.contains(preference)
    }

    func removePreference(_ preference: DietaryPreferenceDTO) {
        state.dietaryPreferences.remove(at: state.dietaryPreferences.firstIndex(of: preference)!)
    }
}
