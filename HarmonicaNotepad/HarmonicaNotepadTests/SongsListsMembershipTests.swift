import Foundation
@testable import HarmonicaNotepad
import SwiftData
import Testing

@Suite("Songs lists membership")
struct SongsListsMembershipTests {
    private let _service = SongsListsServiceImpl()

    @Test("a song added to a list is reported as being in a list")
    func addedSongIsInList() throws {
        let (context, song, lists) = try _makeFixture(listCount: 1)

        #expect(_service.isInList(songId: song.id, in: context) == false)
        _service.add(song.id, to: lists[0].id, in: context)

        #expect(_service.isInList(songId: song.id, in: context))
    }

    @Test("removing a song from one list leaves it in the other lists")
    func removeFromOneList() throws {
        let (context, song, lists) = try _makeFixture(listCount: 2)
        lists.forEach { _service.add(song.id, to: $0.id, in: context) }

        _service.removeSong(song.id, from: lists[0], in: context)

        let links = try context.fetch(FetchDescriptor<SongsListData>())
        #expect(links.map { $0.songsList?.id } == [lists[1].id])
        #expect(_service.isInList(songId: song.id, in: context))
    }

    @Test("removing a song from all lists clears every list")
    func removeFromAllLists() throws {
        let (context, song, lists) = try _makeFixture(listCount: 2)
        lists.forEach { _service.add(song.id, to: $0.id, in: context) }

        _service.removeFromAllLists(song.id, in: context)

        #expect(try context.fetch(FetchDescriptor<SongsListData>()).isEmpty)
        #expect(_service.isInList(songId: song.id, in: context) == false)
    }

    @Test("adding the same song to the same list twice keeps one entry")
    func addingTwiceKeepsOneEntry() throws {
        let (context, song, lists) = try _makeFixture(listCount: 1)

        _service.add(song.id, to: lists[0].id, in: context)
        _service.add(song.id, to: lists[0].id, in: context)

        #expect(try context.fetch(FetchDescriptor<SongsListData>()).count == 1)
    }

    @Test("adding a new list inserts and saves it")
    func addingListSavesIt() throws {
        let (context, _, lists) = try _makeFixture(listCount: 1)
        let newList = SongsList(name: "Blues Classics")

        _service.add(newList, in: context)

        let descriptor = FetchDescriptor<SongsList>(sortBy: [SortDescriptor(\.name)])
        let names = try context.fetch(descriptor).map(\.name)
        #expect(names == ["Blues Classics", lists[0].name])
        #expect(context.hasChanges == false)
    }

    @Test("saving changes persists an edited list")
    func savingChangesPersistsEdit() throws {
        let (context, _, lists) = try _makeFixture(listCount: 1)
        lists[0].name = "Renamed"
        #expect(context.hasChanges)

        _service.saveChanges(in: context)

        #expect(context.hasChanges == false)
    }

    @Test("resetting other defaults keeps only the excluded list as default")
    func resetOtherDefaults() throws {
        let (context, _, lists) = try _makeFixture(listCount: 3)
        lists.forEach { $0.isDefault = true }

        _service.resetOtherDefaults(except: lists[1].id, in: context)

        #expect(lists.map(\.isDefault) == [false, true, false])
    }

    // MARK: - Private
    private func _makeFixture(listCount: Int) throws -> (ModelContext, HarmonicaSong, [SongsList]) {
        let container = SwiftDataCoreServiceImpl(
            fileFactory: SwiftDataServiceFileFactoryImpl(),
            fileEncryptor: FileEncryptorImpl()
        ).previewContainer()
        let context = ModelContext(container)

        let song = HarmonicaSong.new()
        song.title = "Oh Susanna"
        context.insert(song)

        let lists = (1...listCount).map { SongsList(name: "List \($0)") }
        lists.forEach { context.insert($0) }
        try context.save()

        return (context, song, lists)
    }
}
