//
//  NutritionalIntakesCardView.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//
import SwiftUI

struct NutritionalIntakesCard: View {
    let state: NutrionalIntakesCardUIState

    var body: some View {
        HStack(spacing: 4) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Calories").font(.callout)
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text("\(state.calories)").font(.title.bold())
                    Text("Kcal").font(.subheadline)
                }
            }

            HStack(alignment: .top) {
                MacroSummaryColumn(macro: .protein, grams: state.proteins)
                    .frame(maxWidth: .infinity)
                MacroSummaryColumn(macro: .carbohydrates, grams: state.carbs)
                    .frame(maxWidth: .infinity)
                MacroSummaryColumn(macro: .lipids, grams: state.fats)
                    .frame(maxWidth: .infinity)
            }
        }
        .foregroundStyle(.white)
        .padding(10)
        .glassEffect(.clear, in: .rect(cornerRadius: 16.0))
    }
}

private struct MacroSummaryColumn: View {
    let macro: Macronutrient
    let grams: Int

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 2) {
                Image(macro.iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 26, height: 26)
                Text(macro.title).font(.footnote)
            }
            Text("\(grams)").font(.title2.bold())
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NutritionalIntakesCard(
        state: NutrionalIntakesCardUIState(calories: 1400, proteins: 321, carbs: 132, fats: 213)
    )
}
