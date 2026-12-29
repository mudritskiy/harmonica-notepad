//
//  KeySetupView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 31.05.2025.
//

import MusicTheory
import SwiftUI

struct KeySetupView: View {
    // MARK: - Properties
    @State private var _selectedKey: Key
    @State private var _fittingHeight: CGFloat = 0

    private let _onSelect: (Key) -> Void
    private let _allKeys: [Key] = Key.keysWithSharps
    private let _columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var _detent: PresentationDetent { _fittingHeight > 0 ? .height(_fittingHeight) : .medium }

    // MARK: - Init
    init(key: Key, onSelect: @escaping (Key) -> Void) {
        __selectedKey = State(initialValue: key)
        _onSelect = onSelect
    }

    var body: some View {
        NavigationStack {
            _contentView()
                .navigationTitle("Set Key")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { _toolbarContent() }
        }
        .presentationDetents([_detent])
    }

    // MARK: - Private
    private func _contentView() -> some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Choose Key")
                    .font(FontToken.title3.value)
                    .foregroundStyle(Theme.colors.text.secondary.color)
                    .padding(.top, 8)

                _keysGrid()
                    .padding(.horizontal, 16)
            }
            .padding(.bottom, 16)
        }
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentSize.height + geometry.contentInsets.top
        } action: { _, height in
            _fittingHeight = height
        }
    }

    private func _keysGrid() -> some View {
        LazyVGrid(columns: _columns, spacing: 12) {
            ForEach(Array(_allKeys.enumerated()), id: \.offset) { _, key in
                Button {
                    _selectedKey = key
                } label: {
                    _cellContent(with: key)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func _toolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .confirmationAction) {
            Button("Select") {
                _onSelect(_selectedKey)
            }
        }
    }

    private func _cellContent(with key: Key) -> some View {
        let fontWeight: Font.Weight = _selectedKey == key ? .bold : .regular
        return Text(key.description)
            .font(FontToken.title3.value)
            .fontWeight(fontWeight)
            .foregroundStyle(Theme.colors.text.secondary.color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                _cellContentBackground(with: key)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func _cellContentBackground(with key: Key) -> some View {
        let isSelected = _selectedKey == key
        let fillColor = isSelected ? Theme.colors.background.header.color : Color.clear
        let lineWidth: CGFloat = isSelected ? 2 : 1
        return RoundedRectangle(cornerRadius: 12)
            .fill(fillColor)
            .strokeBorder(
                Theme.colors.text.secondary.color,
                lineWidth: lineWidth
            )
    }
}
