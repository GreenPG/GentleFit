//
//  ActivitySortMenuComponent.swift
//  GentleFit
//
//  Created by Apprenant76 on 07/12/2026.
//

import SwiftUI

struct ActivitySortMenuComponent: View {
    @Binding var sortOption: ActivitySortOption
    @Binding var sortOrder: ActivitySortOrder

    var body: some View {
        Menu {
            Picker("Sort by", selection: $sortOption) {
                ForEach(ActivitySortOption.allCases) { option in
                    Text(option.label).tag(option)
                }
            }
            Picker("Order", selection: $sortOrder) {
                ForEach(ActivitySortOrder.allCases) { order in
                    Label(order.label, systemImage: order.systemImage)
                        .tag(order)
                }
            }
        } label: {
            Label("Trier", systemImage: "arrow.up.arrow.down")
        }
    }
}
