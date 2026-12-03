//
//  ActivityRowComponent.swift
//  GentleFit
//
//  Created by Apprenant76 on 03/12/2026.
//

import SwiftUI

struct ActivityRowComponent: View {

    var symbolName: String
    var activityName: String
    var calories: Int
    var duration: String

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            Image(systemName: symbolName)
                 .font(.largeTitle)
                 .foregroundStyle(.accent)
                 .frame(width: 50)
             VStack(alignment: .leading) {
                 Text(activityName.capitalized)
                     .font(.callout)
                     .foregroundStyle(.white)
                 Text("\(calories)kcal")
                     .font(.title)
                     .foregroundStyle(.accent)
             }
            Text(duration)
                 .font(.title)
                 .bold()
                 .kerning(0.38)
                 .multilineTextAlignment(.trailing)
                 .foregroundColor(.white)
         }
    }
}

#Preview {
    ActivityRowComponent(symbolName: "figure.outdoor.cycle", activityName: "Cyclisme", calories: 248, duration: "1:00:00")
}
