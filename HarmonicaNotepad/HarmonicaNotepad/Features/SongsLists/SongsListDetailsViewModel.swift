//
//  SongsListDetailsViewModel.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftData
import SwiftUI

@Observable
final class SongsListDetailsViewModel {
    // MARK: - Dependencies
    private let _modelContext: ModelContext
    private let _songsListsService: SongsListsService

    // MARK: - Properties
    var name: String = .empty
    var color = Color(hex: "FF5733")
    var comment: String = .empty
    var isDefault = false

    private let _songsList: SongsList
    private let _isNewSongsList: Bool

    var isEditing: Bool { !_songsList.name.isEmpty }

    // MARK: - Init
    init(songsList: SongsList?, modelContext: ModelContext, songsListsService: SongsListsService) {
        _modelContext = modelContext
        _songsListsService = songsListsService
        _songsList = songsList ?? SongsList(name: .empty)
        _isNewSongsList = songsList == nil
        if let songsList {
            name = songsList.name
            color = Color(hex: songsList.color)
            comment = songsList.comment
            isDefault = songsList.isDefault
        }
    }

    func save() {
        _songsList.name = name
        _songsList.color = color.hex
        _songsList.comment = comment
        if isDefault && !_songsList.isDefault {
            _songsListsService.resetOtherDefaults(except: _songsList.id, in: _modelContext)
        }
        _songsList.isDefault = isDefault

        if _isNewSongsList {
            _songsListsService.add(_songsList, in: _modelContext)
        } else {
            _songsListsService.saveChanges(in: _modelContext)
        }
    }
}
