//
//  ToolbarButtonPlayView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 20.03.2026.
//

import SwiftUI

struct ToolbarButtonPlayView: View {
    // MARK: - Properties
    @State private var _isAnimating = false

    let isPlaying: Bool
    let onTap: Action
    private let _animationDuration: TimeInterval = 0.75

    var body: some View {
        _button()
            .task(id: isPlaying) {
                guard isPlaying else {
                    _isAnimating = false
                    return
                }

                await _animatePlaying()
            }
    }

    // MARK: - Private
    private func _button() -> some View {
        Button(action: onTap) {
            _iconPlay()
        }
        .buttonStyle(.plain)
    }

    private func _iconPlay() -> some View {
        _iconPlayContent()
            .id(isPlaying)
            .transition(
                .scale(scale: 0.6)
                    .combined(with: .opacity)
            )
            .animation(.linear, value: _isAnimating)
            .animation(.linear, value: isPlaying)
    }

    private func _iconPlayContent() -> some View {
        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
            .resizable()
            .frame(width: 28, height: 28)
            .scaleEffect(_isAnimating ? 0.9 : 1)
            .offset(x: isPlaying ? 1 : 4)
            .foregroundStyle(Theme.colors.background.secondary.color)
            .padding(.all, 16)
            .background {
                ButtonBackgroundView()
            }
    }

    private func _animatePlaying() async {
        try? await Task.sleep(for: .milliseconds(50))

        guard !Task.isCancelled else { return }

        while !Task.isCancelled {
            withAnimation(.easeInOut(duration: _animationDuration)) {
                _isAnimating = true
            }
            try? await Task.sleep(for: .seconds(_animationDuration))
            guard !Task.isCancelled else { break }

            withAnimation(.easeInOut(duration: _animationDuration)) {
                _isAnimating = false
            }
            try? await Task.sleep(for: .seconds(_animationDuration))
        }
    }
}
