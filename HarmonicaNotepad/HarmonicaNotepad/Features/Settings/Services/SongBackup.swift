//
//  SongBackup.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation

struct SongBackup: Codable {
    let id: SongId
    let title: String
    let artist: String
    let comments: String
    let melody: MelodyWrapper
    let additionalData: SongAdditionalData
}
