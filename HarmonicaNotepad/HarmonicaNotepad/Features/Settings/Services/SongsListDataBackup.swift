//
//  SongsListDataBackup.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation

struct SongsListDataBackup: Codable {
    let id: SongsListDataId
    let songsListId: SongsListId
    let songId: SongId
    let addedDate: Date
}
