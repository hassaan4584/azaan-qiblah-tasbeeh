//
//  CustomTasbeehSection.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 24.05.26.
//

import SwiftUI

struct CustomTasbeehSection: View {
    let tasbeehs: [TasbeehItem]
    let onCreate: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Your Custom Tasbeehs")

            if tasbeehs.isEmpty {
                Button("Create Custom Tasbeeh", systemImage: "plus.circle", action: onCreate)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .buttonStyle(.bordered)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(tasbeehs) { tasbeeh in
                            NavigationLink(value: tasbeeh.id) {
                                TasbeehSummaryCard(tasbeeh: tasbeeh)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }
}
