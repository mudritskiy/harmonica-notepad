//
//  SongPlaybackProgressView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 25.12.2026.
//

import SwiftUI

struct SongPlaybackProgressView: View {
    // MARK: - Properties
    let melody: Melody
    let playerEventStream: () -> AsyncStream<PlayerEvent>

    @State private var _progress: Double = 0
    @State private var _elapsed: TimeInterval = 0

    private var _total: TimeInterval { melody.duration() }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            _track()
            _timeLabel()
        }
        .task {
            await _observePlayerEvents()
        }
    }

    // MARK: - Private
    private func _track() -> some View {
        GeometryReader { geometry in
            let fillWidth = geometry.size.width * _progress
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.colors.separator.color)
                Capsule()
                    .fill(Theme.colors.background.play.color)
                    .frame(width: fillWidth)
            }
        }
        .frame(height: 4)
    }

    private func _timeLabel() -> some View {
        let elapsedText = _formatted(_elapsed)
        let totalText = _formatted(_total)
        return Text("\(elapsedText) / \(totalText)")
            .font(FontToken.caption.value)
            .monospacedDigit()
            .foregroundStyle(Theme.colors.text.secondary.color)
    }

    private func _observePlayerEvents() async {
        let stream = playerEventStream()
        for await event in stream {
            switch event {
                case .play(let index):
                    guard let index else { continue }

                    _showProgress(at: index)
                case .stop:
                    _resetProgress()
            }
        }
    }

    private func _showProgress(at index: Int) {
        let total = _total
        guard total > 0 else { return }

        let start = _duration(of: melody.notes.prefix(index))
        let end = _duration(of: melody.notes.prefix(index + 1))
        _elapsed = start
        withAnimation(.linear(duration: end - start)) {
            _progress = end / total
        }
    }

    private func _resetProgress() {
        _elapsed = 0
        withAnimation(.easeOut(duration: 0.2)) {
            _progress = 0
        }
    }

    private func _duration(of notes: ArraySlice<MelodyNote>) -> TimeInterval {
        let tempo = melody.tempo
        let duration = notes.reduce(0) { $0 + tempo.duration(of: $1.value) }
        return duration
    }

    private func _formatted(_ time: TimeInterval) -> String {
        let totalSeconds = Int(time.rounded())
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        let text = String(format: "%d:%02d", minutes, seconds)
        return text
    }
}
