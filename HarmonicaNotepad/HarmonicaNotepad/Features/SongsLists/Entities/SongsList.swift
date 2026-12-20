//
//  SongsList.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 30.11.2025.
//

import SwiftData
import SwiftUI

typealias SongsListId = UUID

@Model
final class SongsList {
    // MARK: - Properties
    @Attribute(.unique) var id: SongsListId = UUID()
    var createdDate = Date()
    var name: String
    var color = "FF5733"
    var comment = String.empty
    var isDefault = false

    @Relationship(deleteRule: .cascade, inverse: \SongsListData.songsList) var songsData: [SongsListData] = []

    // MARK: - Init
    init(name: String, color: String = "FF5733", comment: String = .empty, isDefault: Bool = false) {
        id = UUID()
        self.name = name
        self.color = color
        self.comment = comment
        self.isDefault = isDefault
    }

    var lastAddedDate: Date { songsData.max(by: { $0.addedDate < $1.addedDate })?.addedDate ?? createdDate }
}
