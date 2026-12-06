//
//  TempoSetupView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 31.05.2025.
//

import MusicTheory
import SwiftUI

struct TempoSetupView: View {
    // MARK: - Properties
    @State private var _selectedBpm: TempoStyle

    private let _onSelect: (Tempo) -> Void

    // MARK: - Init
    init(tempo: Double, onSelect: @escaping (Tempo) -> Void) {
        __selectedBpm = State(initialValue: TempoStyle.tempo(for: Int(tempo)))
        _onSelect = onSelect
    }

    var body: some View {
        NavigationStack {
            _contentView()
                .navigationTitle("Set Tempo")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { _toolbarContent() }
        }
    }

    // MARK: - Private
    private func _toolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .confirmationAction) {
            Button("Select") {
                let tempo = Tempo(bpm: Double(_selectedBpm.rawValue))
                _onSelect(tempo)
            }
        }
    }

    private func _contentView() -> some View {
        Form {
            _temposSection()

            Section {
                _selectedItem()
            }
        }
    }

    private func _temposSection() -> some View {
        Section {
            ForEach(TempoStyle.allCases, id: \.self) { style in
                Button {
                    _selectedBpm = style
                } label: {
                    _tempoItem(with: style)
                }
                .buttonStyle(.plain)
                .listRowBackground(_rowBackground(for: style))
            }
        } header: {
            Text("Available Tempos")
                .font(FontToken.title3.value)
                .foregroundStyle(Theme.colors.text.tertiary.color)
        }
    }

    private func _rowBackground(for style: TempoStyle) -> Color {
        _selectedBpm == style ? Theme.colors.background.primaryTinted.color.opacity(0.5) : Color.clear
    }

    private func _tempoItem(with style: TempoStyle) -> some View {
        HStack {
            Text(style.presentation)
                .font(FontToken.headline.value)
                .foregroundStyle(Theme.colors.text.primary.color)

            Spacer()

            Text("\(style.rawValue) bpm")
                .font(FontToken.headline.value)
                .foregroundStyle(Theme.colors.text.tertiary.color)
                .font(.body.monospacedDigit())
        }
        .contentShape(Rectangle())
    }

    private func _selectedItem() -> some View {
        HStack {
            Text("Selected Tempo")
                .font(FontToken.headline.value)
                .foregroundStyle(Theme.colors.text.primary.color)
            Spacer()
            Text("\(_selectedBpm.presentation) — \(_selectedBpm.rawValue) bpm")
                .font(FontToken.headline.value)
                .foregroundStyle(Theme.colors.text.tertiary.color)
        }
    }
}
