//
//  MealCardView.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//

import SwiftUI

struct MealCardView: View {
    @Environment(MealsViewModel.self) var viewModel

    var body: some View {
        VStack{
            if viewModel.state.meals.isEmpty {
                ContentUnavailableView {
                    Label(
                        "Pas encore de repas enregistré pour ce jour",
                        systemImage: "fork.knife"
                    )
                }
            } else {
                ForEach(viewModel.state.meals) { meal in
                    MealRowView(
                        meal: meal,
                        isExpanded: viewModel.isExpanded(meal),
                        onToggle: {
                            withAnimation(.easeInOut(duration: 0.25)) { viewModel.toggle(meal) }
                        }
                    )
                    if meal.id != viewModel.state.meals.last?.id {
                        Divider()
                            .overlay(.card)
                            .padding(.horizontal, 10)
                    }
                }
            }
        }
        .foregroundStyle(.white)
        .padding(10)
        .glassEffect(.clear, in: .rect(cornerRadius: 16.0))
    }
}

struct MealRowView: View {
    let meal: MealModel
    let isExpanded: Bool
    let onToggle: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Button(action: onToggle) {
                header
            }
            .buttonStyle(.plain)

            if isExpanded {
                MealMacrosRow(proteins: meal.proteins, carbs: meal.carbs, fats: meal.fats)
                VStack(spacing: 4) {
                    ForEach(meal.foods) { FoodRowView(food: $0) }
                }
            }
        }
        .foregroundStyle(.white)
        .padding(10)
        .clipped()
    }

    private var header: some View {
        HStack {
            Text(meal.type.rawValue)
                .font(.body.weight(.semibold))
                .frame(width: 125, alignment: .leading)
            Spacer()
            Text("\(meal.calories)")
                .font(.callout.weight(.semibold))
            Spacer()
            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                .font(.body.weight(.medium))
        }
        .padding(10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(isExpanded ? "Replier" : "Déplier")
    }
}

struct MealMacrosRow: View {
    let proteins: Int
    let carbs: Int
    let fats: Int

    var body: some View {
        HStack {
            VStack {
                VStack(spacing: 10) {
                    Text("\(proteins)").font(.body.weight(.semibold))
                    Text("Protéines").font(.footnote)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
                VStack(spacing: 10) {
                    Text("\(carbs)").font(.body.weight(.semibold))
                    Text("Glucides").font(.footnote)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
                VStack(spacing: 10) {
                    Text("\(fats)").font(.body.weight(.semibold))
                    Text("Lipides").font(.footnote)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            }

        }
        .padding(10)
    }
}

struct FoodRowView: View {
    let food: FoodModel

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(food.name)
                Spacer()
                Text("\(food.quantityInGrams)g")
            }
            .font(.footnote)

            HStack {
                Text("\(food.getCalories())kcal")
                    .font(.subheadline)
                    .padding(10)
                Spacer()
                HStack {
                    MacronutrientBadge(macro: .protein, grams: food.getProteins())
                    MacronutrientBadge(macro: .carbohydrates, grams: food.getCarbs())
                    MacronutrientBadge(macro: .lipids, grams: food.getFats())
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
    }
}

struct FoodSearchRowView: View {
    let food: FoodItemModel

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(food.name)
            }
            .font(.footnote)

            HStack {
                HStack {
                    MacronutrientBadge(macro: .protein, grams: food.proteinsPer100g)
                    MacronutrientBadge(macro: .carbohydrates, grams: food.carbsPer100g)
                    MacronutrientBadge(macro: .lipids, grams: food.carbsPer100g)
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
    }
}
