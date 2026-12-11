//
//  MacronutrientsBadgeView.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//
import SwiftUI

struct MacronutrientBadge: View {
    let macro: Macronutriment
    let grams: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(macro.iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
            Text("\(grams)")
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)
        }
        .padding(10)
        .background(macro.badgeColor, in: Capsule())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HStack {
        ForEach(Macronutriment.allCases) { MacronutrientBadge(macro: $0, grams: 12) }
    }
    .padding()
}
