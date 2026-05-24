//
//  TasbeehSummaryCard.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 24.05.26.
//

import SwiftUI

struct TasbeehSummaryCard: View {
    let tasbeeh: TasbeehItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(tasbeeh.title)
                .font(.headline)
                .lineLimit(2)
                .minimumScaleFactor(0.82)

            Spacer(minLength: 0)

            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text("\(tasbeeh.count)")
                    .font(.title2.weight(.semibold))
                    .monospacedDigit()

                if let maxCount = tasbeeh.maxCount {
                    Text("/ \(maxCount)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
        }
        .frame(width: 156, height: 112, alignment: .leading)
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}
