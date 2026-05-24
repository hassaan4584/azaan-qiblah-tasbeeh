//
//  CommonTasbeehSection.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 24.05.26.
//

import SwiftUI

struct CommonTasbeehSection: View {
    let templates: [TasbeehTemplate]
    let onSelect: (TasbeehTemplate) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Common Tasbeehs")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(templates) { template in
                        Button {
                            onSelect(template)
                        } label: {
                            CommonTasbeehTemplateCard(template: template)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}

private struct CommonTasbeehTemplateCard: View {
    let template: TasbeehTemplate

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(template.title)
                .font(.headline)
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)

            Text(template.defaultMaxCount.map { "Target \($0)" } ?? "No target")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(width: 150, height: 84, alignment: .leading)
        .padding(12)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}
