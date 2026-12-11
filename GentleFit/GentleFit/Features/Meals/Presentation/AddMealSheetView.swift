//
//  AddMealSheetView.swift
//  GentleFit
//
//  Created by Apprenant76 on 11/12/2026.
//

import SwiftUI

struct AddMealSheetView: View {
    @State private var viewModel = AddMealSheetViewModel()
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isSearchFocused

    var body: some View {
        NavigationStack {
            List {
                if !viewModel.state.isSearchActive {
                    Section { typeRow }
                    Section { dateRow }
                }

                Section {
                    if !viewModel.state.isSearchActive {
                        NutritionalIntakesCard(
                            state: NutrionalIntakesCardUIState(
                                calories: viewModel.state.nutrition.calories,
                                proteins: viewModel.state.nutrition.proteins,
                                carbs:  viewModel.state.nutrition.carbs,
                                fats:  viewModel.state.nutrition.fats
                            )
                        )
                    }
                    searchBar
                    if viewModel.state.displayedFoods.isEmpty {
                        Text(viewModel.state.isSearchActive
                             ? "Aucun résultat"
                             : "Touchez la barre de recherche pour ajouter un aliment")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                        .frame(maxWidth: .infinity)
                        .padding(10)
                    } else {
                        if viewModel.state.isSearchActive {
                            ForEach(viewModel.state.displayedFoods, id:\.id) { food in
                                Button { viewModel.select(food as! FoodItemModel) } label: {
                                    FoodSearchRowView(food: food as! FoodItemModel)
//                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityHint("Choisir la quantité")
                            }
                        } else {
                            ForEach(viewModel.state.selectedFoods, id:\.id) { food in
                                FoodRowView(food: food as FoodModel)
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            withAnimation { viewModel.remove(food as FoodModel) }
                                        } label: {
                                            Label("Supprimer", systemImage: "trash")
                                        }
                                        Button { viewModel.edit(food as FoodModel) } label: {
                                            Label("Quantité", systemImage: "slider.horizontal.3")
                                        }
                                        .tint(.accent)
                                    }
                            }
                        }
                    }
                }

                if let message = viewModel.state.errorMessage {
                    Section {
                        Text(message).font(.footnote).foregroundStyle(.red)
                            .listRowBackground(Color.clear)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(10)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .foregroundStyle(.white)
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: viewModel.state.isSearchActive)
            //            .animation(.default, value: viewModel.state.displayedFoods)
            .navigationTitle(viewModel.state.isSearchActive ? "Rechercher un aliment" : "Ajouter un repas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if viewModel.state.isSearchActive {
                        Button("Back", systemImage: "chevron.backward") { viewModel.deactivateSearch() }
                            .accessibilityLabel("Retour")
                    } else {
                        Button("Close", systemImage: "xmark") { dismiss() }
                            .accessibilityLabel("Close")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Confirm", systemImage: "checkmark") {
                        Task {
                            if await viewModel.save() {
                                dismiss()
                            }
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.accent)
                    .disabled(!viewModel.state.canSave)
                    .accessibilityLabel("Enregistrer le repas")
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        //        .presentationBackground(Theme.Colors.sheetBackground)
        .preferredColorScheme(.dark)
        .onChange(of: isSearchFocused) { _, focused in
            if focused { viewModel.activateSearch() }
        }
        .onChange(of: viewModel.state.isSearchActive) { _, active in
            if !active { isSearchFocused = false }
        }
        .task(id: viewModel.state.searchTaskID) {
            if !viewModel.state.searchText.isEmpty {
                try? await Task.sleep(for: .milliseconds(250))
            }
            guard !Task.isCancelled else { return }
            await viewModel.search()
        }
        .sheet(item: $viewModel.state.activeSheet) { sheet in
            switch sheet {
            case .addFood(let food):
                FoodQuantityView(
                    viewModel: FoodQuantityViewModel(food: food.toFoodModel(), mode: .add)
                ) { quantity in
                    viewModel.addFood(food.toFoodModel(), quantity: quantity)
                }
            case .editFood(let food):
                FoodQuantityView(viewModel: FoodQuantityViewModel(food: food, mode: .edit)) { quantity in
                    viewModel.updateQuantity(of: food, to: quantity)
                }
            case .createFood:
                CreateFoodView() { created in
                    viewModel.didCreateFood(created)
                }
            }
        }
    }

    private static let rowInsets = EdgeInsets(top: 0, leading: 14, bottom: 0, trailing: 14)

    private var typeRow: some View {
        SheetRow(symbol: "fork.knife.circle.fill", title: "Type") {
            Menu {
                ForEach(MealType.allCases) { type in
                    Button(type.title) { viewModel.state.mealType = type }
                }
            } label: {
                Text(viewModel.state.mealType?.title ?? "Sélectionner")
                    .font(.body)
                    .foregroundStyle(.accent)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.15), in: Capsule())
            }
        }
    }

    private var dateRow: some View {
        SheetRow(symbol: "calendar", title: "Date") {
            DatePicker("Date", selection: $viewModel.state.date, displayedComponents: .date)
                .labelsHidden()
                .datePickerStyle(.compact)
                .environment(\.locale, Locale(identifier: "fr_FR"))
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Rechercher un aliment", text: $viewModel.state.searchText)
                    .focused($isSearchFocused)
                    .submitLabel(.search)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !viewModel.state.searchText.isEmpty {
                    Button { viewModel.state.searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Effacer le texte")
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .background(.ultraThinMaterial, in: Capsule())

            Button { viewModel.didTapCreateFood() } label: {
                Image(systemName: "plus")
                    .font(.body.weight(.semibold))
                    .frame(width: 48, height: 48)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Créer un nouvel aliment")
        }
    }
}

// MARK: - Helpers

private struct SheetRow<Trailing: View>: View {
    let symbol: String
    let title: LocalizedStringKey
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(.accent)
            Text(title).font(.body)
            Spacer()
            trailing()
        }
        .padding(.vertical, 6)
        .frame(minHeight: 50)
    }
}

#Preview {
    AddMealSheetView()
}
