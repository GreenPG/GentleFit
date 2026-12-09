//
//  ProfileUIState.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import Foundation

enum ProfileSegment: String, CaseIterable, Identifiable {
    case informations
    case objectifs

    var id: Self { self }

    var label: String {
        switch self {
        case .informations:
            return "Informations"
        case .objectifs:
            return "Objectifs"
        }
    }
}

struct ProfileUIState {
    var profile: ProfileModel? = nil
    var selectedSegment: ProfileSegment = .informations
    var isLoading = false
    var errorMessage: String? = nil
    var isWeightSheetPresented = false
    var isEditProfileSheetPresented = false
}
