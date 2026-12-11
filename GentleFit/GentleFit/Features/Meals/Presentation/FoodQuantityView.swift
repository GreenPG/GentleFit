//
//  FoodQuantityView.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//
import SwiftUI

struct FoodQuantityView: View {
    @State var viewModel: FoodQuantityViewModel
    @Environment(\.dismiss) private var dismiss
    let onConfirm: (Int) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text(viewModel.state.food.name)
                .font(.title3.weight(.semibold))
                .padding(.top, 24)

            HStack(spacing: 16) {
                stepButton("minus", label: "Diminuer la quantité") { viewModel.decrement() }

                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    TextField("0", text: $viewModel.state.quantityText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .font(.largeTitle.bold())
                        .frame(width: 120)
                        .accessibilityLabel("Quantité en grammes")
                    Text("g").font(.title3)
                }

                stepButton("plus", label: "Augmenter la quantité") { viewModel.increment() }
            }

            FoodRowView(food: viewModel.state.previewFood)
                .padding(.vertical, 10)

            HStack(spacing: 10) {
                Button("Annuler") { dismiss() }
                    .buttonStyle(.bordered)
                    .tint(.white)

                Button(viewModel.state.confirmTitle) {
                    if let quantity = viewModel.state.quantity { onConfirm(quantity) }
                }
                .buttonStyle(.borderedProminent)
                .tint(.accent)
                .disabled(!viewModel.state.isValid)
            }
            .controlSize(.large)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .foregroundStyle(.white)
        .presentationDetents([.height(460), .large])
        .presentationDragIndicator(.visible)
//        .presentationBackground(Theme.Colors.sheetBackground)
        .preferredColorScheme(.dark)
    }


    private func stepButton(_ symbol: String, label: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3.weight(.semibold))
                .frame(width: 48, height: 48)
                .background(.ultraThinMaterial, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
