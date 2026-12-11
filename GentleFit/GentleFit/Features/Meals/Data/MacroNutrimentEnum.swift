//
//  MacroNutrientEnum.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//

import SwiftUI

enum Macronutriment: String, CaseIterable, Identifiable {
    case protein, carbohydrates, lipids

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .protein: "Protéines"
        case .carbohydrates: "Glucides"
        case .lipids: "Lipides"
        }
    }

    var iconName: String {
        switch self {
        case .protein: "icon-proteins"
        case .carbohydrates: "icon-carbs"
        case .lipids: "icon-fats"
        }
    }

    var badgeColor: Color {
        switch self {
        case .protein: .proteins
        case .carbohydrates: .carbs
        case .lipids: .fats
        }
    }
}
