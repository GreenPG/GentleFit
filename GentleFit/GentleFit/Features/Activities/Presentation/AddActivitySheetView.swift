//

//  AddActivitySheet.swift
//  GentleFit
//
//  Created by Apprenant76 on 06/12/2026.
//

import SwiftUI

enum ActivePicker {
    case activity
    case duration
    case startTime
    case startDate
    case calories
    case none
}

struct AddActivitySheetView: View {
    @Environment(\.dismiss) var dismiss
    @State var viewModel = AddActivityViewModel()

    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    Section {
                        HStack {
                            Label("Type", systemImage: "figure.run")
                            Spacer()
                            Button(
                                viewModel.state.selectedActivity?.name.capitalized ?? "Activité"
                            ) {
                                withAnimation {
                                    viewModel.togglePicker(pickerValue: .activity)
                                }
                            }
                            .buttonStyle(.bordered)
                        }
                        if viewModel.state.activePicker == .activity {
                            Picker("", selection: $viewModel.state.selectedActivity) {
                                ForEach(viewModel.state.activityTypes) { activityType in
                                    Text(activityType.name.capitalized)
                                        .tag(activityType)
                                }
                            }
                            .pickerStyle(.wheel)
                        }
                    }
                    Section {
                        HStack {
                            Label("Durée", systemImage: "timer")
                            Spacer()
                            Button(viewModel.state.durationString) {
                                withAnimation {
                                    viewModel.togglePicker(pickerValue: .duration)
                                }
                            }
                            .buttonStyle(.bordered)
                            .tint(.white)
                        }
                        if viewModel.state.activePicker == .duration {
                            ZStack {
                                Capsule()
                                    .fill(Color(white: 0.25))
                                    .frame(height: 36)
                                HStack(spacing: 0) {
                                    Picker("Hours", selection: $viewModel.state.selectedHours) {
                                        ForEach(viewModel.state.hours, id: \.self) { hour in
                                            Text(String(format: "%02d", hour))
                                                .font(.title2)
                                                .tag(hour)
                                        }
                                    }
                                    .pickerStyle(.wheel)
                                    .frame(width: 90)
                                    Text("h")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                        .padding(.trailing, 24)
                                    Picker("Minutes", selection: $viewModel.state.selectedMinutes) {
                                        ForEach(viewModel.state.minutes, id: \.self) { minute in
                                            Text(String(format: "%02d", minute))
                                                .font(.title2)
                                                .tag(minute)
                                        }
                                    }
                                    .pickerStyle(.wheel)
                                    .frame(width: 90)
                                    .clipped()
                                    Text("min")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                        HStack {
                            Label("Début", systemImage: "calendar")
                            Spacer()
                            Button(viewModel.state.formattedDateBadge) {
                                withAnimation {
                                    viewModel.togglePicker(pickerValue: .startDate)
                                }
                            }
                            .tint(.white)
                            .buttonStyle(.bordered)
                            Button(viewModel.state.formattedTimeBadge) {
                                withAnimation {
                                    viewModel.togglePicker(pickerValue: .startTime)
                                }
                            }
                            .tint(.white)
                            .buttonStyle(.bordered)
                        }
                        if viewModel.state.activePicker == .startDate {
                            DatePicker(
                                "",
                                selection: $viewModel.state.activityDate,
                                displayedComponents: .date
                            )
                            .datePickerStyle(.graphical)
                        }
                        if viewModel.state.activePicker == .startTime {
                            DatePicker(
                                "",
                                selection: $viewModel.state.activityTime,
                                displayedComponents: .hourAndMinute
                            )
                            .datePickerStyle(.wheel)
                        }
                    }
                    Section {
                        HStack {
                            Label("Dépenses caloriques", systemImage: "flame")
                            Spacer()
                            Button("\(viewModel.state.selectedCalories) kcal") {
                                withAnimation {
                                    viewModel.togglePicker(pickerValue: .calories)
                                }
                            }
                            .buttonStyle(.bordered)
                            .tint(.white)
                        }
                        if viewModel.state.activePicker == .calories {
                            Picker("", selection: $viewModel.state.selectedCalories) {
                                ForEach(viewModel.state.calories, id: \.self) { calorie in
                                    Text(String("\(calorie) kcal"))
                                        .font(.title2)
                                        .tag(calorie)
                                }

                            }
                            .pickerStyle(.wheel)
                        }
                    }
                }
            }
            .navigationTitle("Ajouter une activité")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", systemImage: "xmark") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Confirm", systemImage: "checkmark") {
                        Task {
                            await viewModel.submitActivity()
                            dismiss()
                        }
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(viewModel.state.selectedActivity == nil)
                }
            }
        }
        .task {
            await viewModel.fetchActivitySubTypes()
        }
    }
}

#Preview {
    AddActivitySheetView()
        .colorScheme(.dark)
}
