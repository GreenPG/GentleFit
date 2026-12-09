//
//  ProfileInfoRow.swift
//  GentleFit
//
//  Created by Apprenant76 on 09/12/2026.
//

import SwiftUI

struct ProfileInfoRow: View {
    let title: String?
    let value: String?

    var body: some View {
        HStack {
            if let title {
                Text(title)
                    .font(.body)
                    .foregroundStyle(.primary)
            }
            Spacer(minLength: 12)
            if let value {
                Text(value)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
