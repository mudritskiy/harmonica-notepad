//
//  HarmonicaLayoutConfigurationView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 20.06.2025.
//

import SwiftUI

struct HarmonicaLayoutConfigurationView: View {
    // MARK: - Properties
    @Bindable private var _configuration: HarmonicaLayoutConfiguration

    // MARK: - Init
    init(configuration: HarmonicaLayoutConfiguration) {
        _configuration = configuration
    }

    var body: some View {
        NavigationStack {
            Form {
                _bendsSection()
                _techniquesSection()
            }
            .navigationTitle("Layout Configuration")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Private
    private func _bendsSection() -> some View {
        Section {
            _bendLevelRow()
        } header: {
            _sectionHeader("Bends")
        }
    }

    private func _bendLevelRow() -> some View {
        HStack {
            Text("Bend Level")
                .font(FontToken.headline.value)
                .foregroundStyle(Theme.colors.text.secondary.color)

            Spacer()

            ForEach(NoteTechnique.BendLevel.allCases, id: \.self) { level in
                BendButtonView(
                    level: level,
                    isSelected: _configuration.bendsLevel == level
                ) {
                    _configuration.bendsLevel = level
                }
            }
        }
    }

    private func _techniquesSection() -> some View {
        Section {
            CheckboxView(
                title: "Overbands",
                isChecked: $_configuration.isOverbandsOn
            )
            CheckboxView(
                title: "Blow bends",
                isChecked: $_configuration.isBlowBendsOn
            )
            CheckboxView(
                title: "Draw bends",
                isChecked: $_configuration.isDrawBendsOn
            )
        } header: {
            _sectionHeader("Techniques")
        }
    }

    private func _sectionHeader(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .font(FontToken.title3.value)
            .foregroundStyle(Theme.colors.text.primary.color)
    }
}

// MARK: - CheckboxView
private struct CheckboxView: View {
    let title: String
    @Binding var isChecked: Bool

    var body: some View {
        Button {
            isChecked.toggle()
        } label: {
            _rowContent()
        }
        .buttonStyle(.plain)
    }

    // MARK: - Private
    private var _iconName: String { isChecked ? "checkmark.square.fill" : "square" }

    private func _rowContent() -> some View {
        HStack {
            Image(systemName: _iconName)
                .font(FontToken.body2.value)
                .foregroundStyle(Theme.colors.text.secondary.color)
                .imageScale(.large)

            Text(title)
                .font(FontToken.headline.value)
                .foregroundStyle(Theme.colors.text.secondary.color)

            Spacer()
        }
        .contentShape(Rectangle())
    }
}

// MARK: - BendButtonView
private struct BendButtonView: View {
    let level: NoteTechnique.BendLevel
    let isSelected: Bool
    let onTap: Action

    var body: some View {
        Button(action: onTap) {
            Text(String(level.rawValue))
                .font(FontToken.headline.value)
                .foregroundStyle(Theme.colors.text.secondary.color)
                .frame(width: 36, height: 36)
                .background {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(_borderColor, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Private
    private var _borderColor: Color { isSelected ? Theme.colors.text.secondary.color : .clear }
}
