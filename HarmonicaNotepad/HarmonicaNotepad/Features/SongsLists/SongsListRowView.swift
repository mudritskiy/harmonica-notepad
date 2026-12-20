//
//  SongsListRowView.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 30.11.2025.
//

import SwiftUI

struct SongsListRowView: View {
    let songsList: SongsList

    var body: some View {
        HStack {
            _colorMarkView()
            _infoView()
            Spacer()
        }
        .stretching()
        .padding(.vertical, 4)
    }

    // MARK: - Private
    private func _colorMarkView() -> some View {
        Circle()
            .fill(Color(hex: songsList.color))
            .frame(width: 20, height: 20)
            .overlay(
                Circle()
                    .stroke(Color.primary.opacity(0.3), lineWidth: songsList.isDefault ? 3 : 0)
            )
    }

    private func _infoView() -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(songsList.name)
                .font(.headline)
                .foregroundStyle(songsList.isDefault ? .blue : .primary)

            _detailsView()
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func _detailsView() -> some View {
        HStack {
            Text("\(songsList.songsData.count) songs")
            Text("•")
            Text(songsList.lastAddedDate, style: .relative)
        }
    }
}
