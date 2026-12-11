//
//  CreateFoodView.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import SwiftUI

struct CreateFoodView: View {
    @State private var viewModel =  CreateFoodViewModel()
    @Environment(\.dismiss) private var dismiss
    let onCreated: (FoodItemModel) -> Void


    var body: some View {
        NavigationStack {
            Form {
                Section("Nom") {
                    TextField("Ex. : Pomme", text: $viewModel.state.name)
                        .textInputAutocapitalization(.sentences)
                        .listRowBackground(Color.card)
                }

                Section("Valeurs pour 100 g") {
                    NutrientField(title: "Calories", unit: "Kcal", text: $viewModel.state.caloriesText) {
                        Image(systemName: "flame.fill").foregroundStyle(.accent)
                    }
                    NutrientField(title: "Protéines", unit: "g", text: $viewModel.state.proteinsText) {
                        Image(Macronutriment.protein.iconName).resizable().scaledToFit()
                    }
                    NutrientField(title: "Glucides", unit: "g", text: $viewModel.state.carbohydratesText) {
                        Image(Macronutriment.carbohydrates.iconName).resizable().scaledToFit()
                    }
                    NutrientField(title: "Lipides", unit: "g", text: $viewModel.state.lipidsText) {
                        Image(Macronutriment.lipids.iconName).resizable().scaledToFit()
                    }
                }
                .listRowBackground(Color.card)

                if let message = viewModel.state.errorMessage {
                    Section {
                        Text(message).font(.footnote).foregroundStyle(.red)
                            .listRowBackground(Color.clear)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Nouvel aliment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("Fermer")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { if let food = await viewModel.save() { onCreated(food) } }
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle)
                    .tint(.accent)
                    .disabled(!viewModel.canSave)
                    .accessibilityLabel("Créer l'aliment")
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
//        .presentationBackground(Theme.Colors.sheetBackground)
        .preferredColorScheme(.dark)
    }
}

private struct NutrientField<Icon: View>: View {
    let title: LocalizedStringKey
    let unit: String
    @Binding var text: String
    @ViewBuilder let icon: () -> Icon

    var body: some View {
        HStack(spacing: 10) {
            icon().frame(width: 22, height: 22)
            Text(title)
            Spacer()
            TextField("0", text: $text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            Text(unit).foregroundStyle(.secondary).frame(width: 36, alignment: .leading)
        }
    }
}
