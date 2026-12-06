//
//  SongsListData.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 30.11.2025.
//

import MusicTheory
import SwiftData
import SwiftUI

typealias SongsListDataId = String

@Model
final class SongsListData {
    // MARK: - Properties
    @Attribute(.unique) var id: SongsListDataId

    var songsList: SongsList?
    var songId: SongId
    var addedDate = Date()

    // MARK: - Init
    init(
        songsList: SongsList,
        songId: SongId,
        addedDate: Date = Date()
    ) {
        id = "\(songsList.id)|\(songId)"
        self.songsList = songsList
        self.songId = songId
        self.addedDate = addedDate
    }
}
