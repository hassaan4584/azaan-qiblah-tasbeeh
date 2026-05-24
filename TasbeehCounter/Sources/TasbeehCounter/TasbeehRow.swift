//
//  TasbeehRow.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 24.05.26.
//

import SwiftUI

struct TasbeehRow: View {
    let tasbeeh: TasbeehItem

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: tasbeeh.isCustom ? "circle.grid.2x2" : "sparkles")
                .font(.title3)
                .foregroundStyle(tasbeeh.isCustom ? Color.accentColor : Color.green)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(tasbeeh.title)
                    .font(.headline)
                    .lineLimit(1)

                Text(tasbeeh.maxCount.map { "Target \($0)" } ?? "No target")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 12)

            Text("\(tasbeeh.count)")
                .font(.title3.weight(.semibold))
                .monospacedDigit()

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}
