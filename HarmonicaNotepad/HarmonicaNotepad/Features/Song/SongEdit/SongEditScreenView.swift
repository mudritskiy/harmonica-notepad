//
//  SongEditScreenView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 22.06.2025.
//

import SwiftUI

struct SongEditScreenView: View {
    // MARK: - Properties
    @Bindable private var _viewModel: SongEditScreenViewModel
    @Binding private var _hasUnsavedChanges: Bool

    @Environment(\.dismiss) private var _dismiss

    // MARK: - Init
    init(viewModel: SongEditScreenViewModel, hasUnsavedChanges: Binding<Bool> = .constant(false)) {
        _viewModel = viewModel
        __hasUnsavedChanges = hasUnsavedChanges
    }

    var body: some View {
        ScrollView {
            _contentView()
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 16)
        .navigationTitle("Description")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            _toolbarContent()
        }
        .background(Theme.colors.background.primary.color)
    }

    // MARK: - Private
    @ToolbarContentBuilder
    private func _toolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                _dismiss()
            } label: {
                Image(systemName: "xmark")
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                _viewModel.saveProperties()
                _hasUnsavedChanges = true
                _dismiss()
            } label: {
                Image(systemName: "checkmark")
            }
        }
    }

    private func _contentView() -> some View {
        VStack(alignment: .center, spacing: .zero) {
            _fieldsContent()
            Spacer()
        }
    }

    private func _fieldsContent() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(HarmonicaSongProperty.allCases, id: \.self) { property in
                let placeholder = _viewModel.songProperties.placeholder(for: property)
                let text = _viewModel.binding(for: property)
                HarmonicaTextEditFieldRounded(
                    title: placeholder,
                    placeholder: placeholder,
                    text: text,
                    limit: 0
                )
            }
        }
    }
}
