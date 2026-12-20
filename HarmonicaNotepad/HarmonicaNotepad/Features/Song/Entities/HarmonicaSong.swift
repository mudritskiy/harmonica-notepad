//
//  HarmonicaSong.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 01.07.2025.
//

import SwiftData
import SwiftUI

typealias SongId = UUID

@Model
final nonisolated class HarmonicaSong: HarmonicaSongProperties {
    // MARK: - Properties
    @Attribute(.unique) var id: SongId

    var title: String
    var artist: String
    var comments: String

    var melody: MelodyWrapper

    private var _additionalData: Data?

    // MARK: - Init
    init(
        id: SongId,
        title: String,
        artist: String = .empty,
        comments: String = .empty,
        melody: MelodyWrapper
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.comments = comments
        self.melody = melody
    }

    static func new() -> HarmonicaSong {
        HarmonicaSong(
            id: SongId(),
            title: .empty,
            melody: MelodyWrapper(Melody())
        )
    }
}

extension HarmonicaSong {
    var extra: SongAdditionalData {
        get {
            guard let data = _additionalData,
                  let decoded = try? JSONDecoder().decode(SongAdditionalData.self, from: data)
            else {
                return SongAdditionalData()
            }

            return decoded
        }
        set {
            _additionalData = try? JSONEncoder().encode(newValue)
        }
    }

    var isFavorite: Bool {
        get { extra.get(for: .isFavorite) ?? false }
        set {
            var data = extra
            data.set(newValue, for: .isFavorite)
            extra = data
        }
    }
}
