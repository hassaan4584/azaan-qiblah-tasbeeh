//
//  TasbeehHomeView.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 24.05.26.
//

import SwiftUI

struct TasbeehHomeView: View {
    let viewModel: TasbeehCounterViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                CommonTasbeehSection(
                    templates: viewModel.commonTasbeehs,
                    onSelect: viewModel.addTemplateAndOpen(_:)
                )
                CustomTasbeehSection(
                    tasbeehs: viewModel.customTasbeehs,
                    onCreate: viewModel.createCustomTasbeehAndOpen
                )
                TasbeehListSection(
                    tasbeehs: viewModel.tasbeehs,
                    persistenceError: viewModel.persistenceError
                )
            }
            .padding(20)
        }
    }
}
