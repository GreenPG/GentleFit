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

    func fetchActivities() async {
        state.isLoading = true
        defer { state.isLoading = false }

        do {
            let data = try await WebService.shared.apiCall(
                url: "\(WebService.url)/activities",
                method: .get,
                responseType: [ActivityDTO].self,
                token: KeychainManager.get("jwttoken")
            )
            allActivities = data.map { $0.toModel() }
            applyFiltersAndSort()
        } catch {
            print(error)
        }
    }
}
