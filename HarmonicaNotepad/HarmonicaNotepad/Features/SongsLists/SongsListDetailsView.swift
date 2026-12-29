//
//  SongsListDetailsView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 30.11.2025.
//

import SwiftUI

struct SongsListDetailsView: View {
    // MARK: - Properties
    @State private var _viewModel: SongsListDetailsViewModel
    @Environment(\.dismiss) private var _dismiss

    // MARK: - Init
    init(viewModel: SongsListDetailsViewModel) {
        __viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            _formView()
                .navigationTitle(_viewModel.isEditing ? "Edit List" : "New List")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    _toolbarContent()
                }
        }
    }

    // MARK: - Private
    private func _formView() -> some View {
        Form {
            _nameSection()
            _colorSection()
            _commentSection()

            Section {
                Toggle("Set as default list", isOn: $_viewModel.isDefault)
            }
        }
        .scrollContentBackground(.hidden)
        .readableWidth()
        .background(Color(.systemGroupedBackground))
    }

    private func _nameSection() -> some View {
        Section("List Name") {
            TextField("e.g. Blues Classics, Fast Songs", text: $_viewModel.name)
                .font(.title3)
                .bold()
        }
    }

    private func _colorSection() -> some View {
        Section("Color") {
            _colorPickerView()
        }
    }

    private func _colorPickerView() -> some View {
        HStack {
            ColorPicker("Pick color", selection: $_viewModel.color, supportsOpacity: false)
                .labelsHidden()

            Spacer()

            Circle()
                .fill(_viewModel.color)
                .frame(width: 44, height: 44)
                .overlay(
                    Circle()
                        .stroke(_viewModel.isDefault ? Color.blue : Color.clear, lineWidth: 3)
                )
                .shadow(radius: 2)
        }
    }

    private func _commentSection() -> some View {
        Section("Comment") {
            TextField("Optional note", text: $_viewModel.comment, axis: .vertical)
                .lineLimit(3...6)
        }
    }

    @ToolbarContentBuilder
    private func _toolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button {
                _dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.title2)
                    .fontWeight(.medium)
            }
            .tint(.primary)
        }

        ToolbarItem(placement: .confirmationAction) {
            Button {
                _viewModel.save()
                _dismiss()
            } label: {
                Image(systemName: "checkmark")
                    .font(.title2)
                    .fontWeight(.semibold)
            }
            .tint(_viewModel.name.isEmpty ? .secondary : .primary)
            .disabled(_viewModel.name.isEmpty)
        }
    }
}
