//
//  SongsListsService.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 29.11.2025.
//

import SwiftData
import SwiftUI

protocol SongsListsService {
    func isInList(songId: SongId, in context: ModelContext) -> Bool
    func add(_ songId: SongId, to songsListId: SongsListId, in context: ModelContext)
    func add(_ songsList: SongsList, in context: ModelContext)
    func saveChanges(in context: ModelContext)
    func resetOtherDefaults(except songsListId: SongsListId, in context: ModelContext)
    func remove(by songId: SongId, in context: ModelContext)
    func removeSong(_ songId: SongId, from songsList: SongsList, in context: ModelContext)
    func removeFromAllLists(_ songId: SongId, in context: ModelContext)
    func deleteSong(_ song: HarmonicaSong, in context: ModelContext)
}
