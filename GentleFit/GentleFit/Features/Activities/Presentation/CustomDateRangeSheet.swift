//
//  CustomDateRangeSheet.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import SwiftUI


struct CustomDateRangeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var startDate: Date
    @Binding var endDate: Date
    var onApply: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Date de début", selection: $startDate, displayedComponents: .date)
                DatePicker("Date de fin", selection: $endDate, in: startDate..., displayedComponents: .date)
            }
            .navigationTitle("Période")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Appliquer") {
                        onApply()
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
