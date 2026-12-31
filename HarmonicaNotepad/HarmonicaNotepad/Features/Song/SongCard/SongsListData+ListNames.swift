//
//  SongsListData+ListNames.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 31.12.2026.
//

import Foundation

extension [SongsListData] {
    func listNamesBySongId(excluding excludedListId: SongsListId? = nil) -> [SongId: [String]] {
        reduce(into: [SongId: [String]]()) { result, entry in
            guard let songsList = entry.songsList, songsList.id != excludedListId else { return }

            result[entry.songId, default: []].append(songsList.name)
        }
        .mapValues { names in
            names.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        }
    }
}
