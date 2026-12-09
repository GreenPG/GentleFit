//
//  ProfileViewModel.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Foundation

@Observable
final class ProfileViewModel {
    var state = ProfileUIState()

    func fetchProfile() async {
        state.isLoading = true
        state.errorMessage = nil
        defer { state.isLoading = false }

        do {
            let dto = try await WebService.shared.apiCall(
                url: "\(WebService.url)/users/me",
                method: .get,
                responseType: ProfileDTO.self,
                token: KeychainManager.get("jwttoken")
            )
            state.profile = dto.toModel()
        } catch is CancellationError {
            return
        } catch let urlError as URLError where urlError.code == .cancelled {
            return
        } catch {
            state.errorMessage = error.localizedDescription
        }
    }
}
