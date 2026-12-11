//
//  MealsView.swift
//  GentleFit
//
//  Created by Apprenant76 on 10/12/2026.
//

import SwiftUI

struct MealsView: View {
    @State private var viewModel = MealsViewModel()
    @State private var offset: CGSize = .zero

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundGradient()
                    .ignoresSafeArea()
                VStack {
                    Text(viewModel.formattedDate)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .accessibilityAdjustableAction { direction in
                            switch direction {
                            case .increment: viewModel.showPreviousDay()
                            case .decrement: viewModel.showNextDay()
                            default: break
                            }

                        }
                        .offset(x: offset.width, y: 0)
                        .gesture(DragGesture(minimumDistance: 30, coordinateSpace: .local)
                            .onChanged { gesture in
                                offset = gesture.translation
                            }
                            .onEnded { value in
                                handleSwipeEnd(width: value.translation.width)
                            }
                        )
                    ScrollView {
                        VStack(alignment: .leading, spacing: 10) {

                            sectionTitle("Apports Nutritionels")
                            NutritionalIntakesCard(
                                state: NutrionalIntakesCardUIState(
                                    calories: viewModel.state.dailyNutrition.calories,
                                    proteins: viewModel.state.dailyNutrition.proteins,
                                    carbs: viewModel.state.dailyNutrition.carbs,
                                    fats: viewModel.state.dailyNutrition.fats
                                )
                            )

                            sectionTitle("Repas")
                            MealCardView()

                            if let message = viewModel.state.errorMessage {
                                Text(message).font(.footnote).foregroundStyle(.red)
                            }
                        }
                        .padding(10)
                    }
                    .overlay { if viewModel.state.isLoading {
                        ProgressView().tint(.white) }
                    }
                    .refreshable {
                    }

                }
            }
            .navigationTitle("Repas")
            .toolbarTitleDisplayMode(.inlineLarge)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button(action: viewModel.didTapCalendar) {
                        Image(systemName: "calendar")
                    }
                    .accessibilityLabel("Choisir une date")

                    Button(action: viewModel.didTapAddMeal) {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Ajouter un repas")
                }
            }
        }
        .task { await viewModel.load() }
        .onChange(of: viewModel.state.selectedDate) { _, _ in
            Task { await viewModel.load() }
        }
        .sheet(isPresented: $viewModel.state.isDatePickerPresented) {
            DatePicker("Date", selection: $viewModel.state.selectedDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .environment(\.locale, Locale(identifier: "fr_FR"))
                .padding()
                .presentationDetents([.medium])
                .preferredColorScheme(.dark)
        }
        .environment(viewModel)
    }

    private func sectionTitle(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(.footnote)
            .foregroundStyle(.white.opacity(0.75))
            .padding(.horizontal, 8)
    }

    private func handleSwipeEnd(width: CGFloat) {
        if abs(width) > 150 {
            let isSwipingRight = width > 0

            // 1. Slide current date off-screen
            withAnimation(.easeOut(duration: 0.2)) {
                offset.width = isSwipingRight ? 500 : -500
            }

            // 2. Wait for exit animation, update date, and jump to opposite side
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                if isSwipingRight {
                    viewModel.showNextDay()
                } else {
                    viewModel.showPreviousDay()
                }

                offset = CGSize(width: isSwipingRight ? -500 : 500, height: 0)

                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    offset = .zero
                }
            }
        } else {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                offset = .zero
            }
        }
        //            if abs(width) > 100 {
        //                withAnimation(.easeOut(duration: 0.25)) {
        //                    offset.width = width > 0 ? 500 : -500
        //                }
        //                if width < 0 {
        //                    viewModel.showPreviousDay()
        //                } else {
        //                    viewModel.showNextDay()
        //                }
        //            } else {
        //                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
        //                    offset = .zero
        //                }
        //            }
    }
}

#Preview {
    MealsView()
        .preferredColorScheme(.dark)
}
