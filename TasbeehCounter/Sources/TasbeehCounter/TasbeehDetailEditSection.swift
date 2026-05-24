//
//  TasbeehDetailEditSection.swift
//  TasbeehCounter
//
//  Created by Hassaan Fayyaz Ahmed on 24.05.26.
//

import SwiftUI

struct TasbeehDetailEditSection: View {
    @Bindable var viewModel: TasbeehDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            TextField("Title", text: $viewModel.title)
                .textFieldStyle(.roundedBorder)
                .font(.headline)
                .onSubmit(viewModel.saveDraft)

            Toggle("Set Max Count", isOn: $viewModel.maxCountEnabled)
                .onChange(of: viewModel.maxCountEnabled) {
                    viewModel.saveDraft()
                }

            if viewModel.maxCountEnabled {
                Stepper(value: $viewModel.maxCount, in: 1...1_000) {
                    LabeledContent("Max Count", value: "\(viewModel.maxCount)")
                }
                .onChange(of: viewModel.maxCount) {
                    viewModel.saveDraft()
                }
            }
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}
