//
//  SectionHeader.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 24.05.26.
//

import SwiftUI

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(.secondary)
    }
}
