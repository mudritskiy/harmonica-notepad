//
//  SongsListDetailsViewModelTests.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation
@testable import HarmonicaNotepad
import SwiftData
import Testing

@Suite("SongsListDetailsViewModel")
struct SongsListDetailsViewModelTests {
    @Test("saving a new default list inserts it and clears the previous default")
    func saveNewDefaultList() throws {
        let context = _makeContext()
        let previousDefault = SongsList(name: "Old Default", isDefault: true)
        context.insert(previousDefault)
        let viewModel = _makeViewModel(songsList: nil, context: context)
        #expect(viewModel.isEditing == false)

        viewModel.name = "Blues Classics"
        viewModel.comment = "Slow ones"
        viewModel.isDefault = true
        viewModel.save()

        let descriptor = FetchDescriptor<SongsList>(predicate: #Predicate { $0.name == "Blues Classics" })
        let savedList = try #require(try context.fetch(descriptor).first)
        #expect(savedList.comment == "Slow ones")
        #expect(savedList.isDefault)
        #expect(previousDefault.isDefault == false)
        #expect(context.hasChanges == false)
    }

    @Test("editing an existing list starts from its values and saves edits in place")
    func editExistingList() throws {
        let context = _makeContext()
        let songsList = SongsList(name: "Fast Songs", comment: "Warm-up", isDefault: true)
        context.insert(songsList)
        try context.save()
        let viewModel = _makeViewModel(songsList: songsList, context: context)
        #expect(viewModel.isEditing)
        #expect(viewModel.name == "Fast Songs")
        #expect(viewModel.comment == "Warm-up")
        #expect(viewModel.isDefault)

        viewModel.name = "Faster Songs"
        viewModel.save()

        #expect(try context.fetch(FetchDescriptor<SongsList>()).map(\.name) == ["Faster Songs"])
        #expect(context.hasChanges == false)
    }

    // MARK: - Private
    private func _makeContext() -> ModelContext {
        let container = SwiftDataCoreServiceImpl(
            fileFactory: SwiftDataServiceFileFactoryImpl(),
            fileEncryptor: FileEncryptorImpl()
        ).previewContainer()
        return ModelContext(container)
    }

    private func _makeViewModel(songsList: SongsList?, context: ModelContext) -> SongsListDetailsViewModel {
        SongsListDetailsViewModel(
            songsList: songsList,
            modelContext: context,
            songsListsService: SongsListsServiceImpl()
        )
    }
}
