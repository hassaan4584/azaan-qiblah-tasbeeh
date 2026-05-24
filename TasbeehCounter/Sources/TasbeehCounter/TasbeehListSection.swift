//
//  TasbeehListSection.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 24.05.26.
//

import SwiftUI

struct TasbeehListSection: View {
    let tasbeehs: [TasbeehItem]
    let persistenceError: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "All Tasbeehs")

            if tasbeehs.isEmpty {
                ContentUnavailableView(
                    "No Tasbeehs",
                    systemImage: "circle.grid.2x2",
                    description: Text("Choose a common tasbeeh or create a custom one.")
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(tasbeehs) { tasbeeh in
                        NavigationLink(value: tasbeeh.id) {
                            TasbeehRow(tasbeeh: tasbeeh)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if let persistenceError {
                Label(persistenceError, systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }
        }
    }
}
