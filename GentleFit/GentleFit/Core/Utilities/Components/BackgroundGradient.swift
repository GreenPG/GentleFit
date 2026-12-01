//
//  BackgroundGradient.swift
//  GentleFit
//
//  Created by Apprenant76 on 01/12/2026.
//

import SwiftUI

struct BackgroundGradient: View {
    var body: some View {
        LinearGradient(
            stops: [
                Gradient.Stop(color: .backgroundStart, location: 0.52),
                Gradient.Stop(color: .backgroundEnd, location: 1.00),
            ],
            startPoint: UnitPoint(x: 0.5, y: 0),
            endPoint: UnitPoint(x: 1, y: 1)
        )
    }
}

#Preview {
    BackgroundGradient()
}
