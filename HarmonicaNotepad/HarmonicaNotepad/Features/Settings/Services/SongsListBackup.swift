//
//  SongsListBackup.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation

struct SongsListBackup: Codable {
    let id: SongsListId
    let createdDate: Date
    let name: String
    let color: String
    let comment: String
    let isDefault: Bool
}
