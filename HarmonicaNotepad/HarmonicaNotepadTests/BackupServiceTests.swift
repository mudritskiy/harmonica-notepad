import Foundation
@testable import HarmonicaNotepad
import MusicTheory
import SwiftData
import Testing
import UniformTypeIdentifiers

@Suite("BackupService")
struct BackupServiceTests {
    @Test("round-trips songs, lists, and list membership through encode/decode")
    func roundTrip() throws {
        let container = SwiftDataCoreServiceImpl(
            fileFactory: SwiftDataServiceFileFactoryImpl(),
            fileEncryptor: FileEncryptorImpl()
        ).previewContainer()
        let context = ModelContext(container)

        let song = HarmonicaSong.new()
        song.title = "Oh Susanna"
        song.artist = "Traditional"
        song.isFavorite = true
        let melody = Melody(
            key: Key(type: .g),
            tempo: Tempo(bpm: 140),
            notes: [
                MelodyNote(note: .default, value: NoteValue(type: .quarter)),
                MelodyNote(
                    note: HarmonicaNote(hole: 2, direction: .draw, technique: .natural, basePitch: .default),
                    value: NoteValue(type: .eighth)
                )
            ]
        )
        song.melody = MelodyWrapper(melody)
        context.insert(song)

        let list = SongsList(name: "Favorites Live Set", color: "FF5733", comment: "Encore", isDefault: true)
        list.createdDate = Date(timeIntervalSince1970: 1_700_000_000.25)
        context.insert(list)
        let link = SongsListData(songsList: list, songId: song.id, addedDate: Date(timeIntervalSince1970: 1_700_000_100.5))
        context.insert(link)
        try context.save()

        let backupService = BackupServiceImpl()
        let payload = try backupService.makeBackupPayload(from: context)
        let encodedData = try backupService.encode(payload)
        let decodedPayload = try backupService.decode(encodedData)

        #expect(decodedPayload.songs.count == 1)
        #expect(decodedPayload.songs[0].title == "Oh Susanna")
        let isFavorite: Bool? = decodedPayload.songs[0].additionalData.get(for: .isFavorite)
        #expect(isFavorite == true)
        #expect(decodedPayload.songsLists.count == 1)
        #expect(decodedPayload.songsLists[0].name == "Favorites Live Set")
        #expect(decodedPayload.songsListData.count == 1)
        #expect(decodedPayload.songsListData[0].songId == song.id)

        let decodedMelody = decodedPayload.songs[0].melody
        #expect(decodedMelody.key == Key(type: .g))
        #expect(decodedMelody.bpm == 140)
        #expect(decodedMelody.notes.count == 2)
        #expect(decodedMelody.notes[0].note.position == HarmonicaNote.default.position)
        // NoteValueTypeWrapper only persists `rate`, not `description`, so compare on
        // rate (the value actually used for duration math) rather than full NoteValue equality.
        #expect(decodedMelody.notes[0].value.rate == NoteValue(type: .quarter).rate)
        #expect(decodedMelody.notes[1].note.hole == 2)
        #expect(decodedMelody.notes[1].note.direction == .draw)
        #expect(decodedMelody.notes[1].note.technique == .natural)
        #expect(decodedMelody.notes[1].value.rate == NoteValue(type: .eighth).rate)

        let freshContainer = SwiftDataCoreServiceImpl(
            fileFactory: SwiftDataServiceFileFactoryImpl(),
            fileEncryptor: FileEncryptorImpl()
        ).previewContainer()
        let freshContext = ModelContext(freshContainer)
        try backupService.restore(decodedPayload, into: freshContext)

        let restoredSongs = try freshContext.fetch(FetchDescriptor<HarmonicaSong>())
        #expect(restoredSongs.count == 1)
        #expect(restoredSongs[0].id == song.id)
        #expect(restoredSongs[0].artist == "Traditional")
        #expect(restoredSongs[0].isFavorite == true)
        #expect(restoredSongs[0].melody.bpm == 140)
        #expect(restoredSongs[0].melody.notes.count == 2)

        let restoredLists = try freshContext.fetch(FetchDescriptor<SongsList>())
        #expect(restoredLists.count == 1)
        #expect(restoredLists[0].id == list.id)
        #expect(restoredLists[0].color == "FF5733")
        #expect(restoredLists[0].comment == "Encore")
        #expect(restoredLists[0].isDefault == true)
        #expect(restoredLists[0].createdDate == list.createdDate)

        let restoredLinks = try freshContext.fetch(FetchDescriptor<SongsListData>())
        #expect(restoredLinks.count == 1)
        #expect(restoredLinks[0].songsList?.id == list.id)
        #expect(restoredLinks[0].addedDate == link.addedDate)
    }

    @Test("dates keep sub-second precision and plain ISO 8601 still decodes")
    func datePrecision() throws {
        let backupService = BackupServiceImpl()
        let exportedAt = Date(timeIntervalSince1970: 1_700_000_000.25)
        let payload = BackupPayload(songs: [], songsLists: [], songsListData: [], exportedAt: exportedAt)
        let encodedData = try backupService.encode(payload)
        let decodedPayload = try backupService.decode(encodedData)
        #expect(decodedPayload.exportedAt == exportedAt)

        let legacyJSONWithoutMilliseconds = """
        {"formatVersion":1,"exportedAt":"2026-01-01T00:00:00Z","songs":[],"songsLists":[],"songsListData":[]}
        """.utf8
        let decodedLegacyPayload = try backupService.decode(Data(legacyJSONWithoutMilliseconds))
        #expect(decodedLegacyPayload.exportedAt == Date(timeIntervalSince1970: 1_767_225_600))
    }

    @Test("restore replaces existing data rather than merging")
    func restoreReplacesExisting() throws {
        let container = SwiftDataCoreServiceImpl(
            fileFactory: SwiftDataServiceFileFactoryImpl(),
            fileEncryptor: FileEncryptorImpl()
        ).previewContainer()
        let context = ModelContext(container)

        let staleSong = HarmonicaSong.new()
        staleSong.title = "Stale Song"
        context.insert(staleSong)

        let staleList = SongsList(name: "Stale List")
        context.insert(staleList)
        let staleLink = SongsListData(songsList: staleList, songId: SongId())
        context.insert(staleLink)

        try context.save()

        let backupService = BackupServiceImpl()
        let incomingSongId = SongId()
        let incomingListId = SongsListId()
        let incomingSong = SongBackup(
            id: incomingSongId,
            title: "Restored Song",
            artist: "",
            comments: "",
            melody: MelodyWrapper(Melody()),
            additionalData: SongAdditionalData()
        )
        let incomingList = SongsListBackup(
            id: incomingListId,
            createdDate: Date(timeIntervalSince1970: 0),
            name: "Restored List",
            color: "FF5733",
            comment: "",
            isDefault: false
        )
        let incomingLink = SongsListDataBackup(
            id: "\(incomingListId)|\(incomingSongId)",
            songsListId: incomingListId,
            songId: incomingSongId,
            addedDate: Date(timeIntervalSince1970: 0)
        )
        let payload = BackupPayload(
            songs: [incomingSong],
            songsLists: [incomingList],
            songsListData: [incomingLink],
            exportedAt: Date(timeIntervalSince1970: 0)
        )

        try backupService.restore(payload, into: context)

        let songs = try context.fetch(FetchDescriptor<HarmonicaSong>())
        #expect(songs.count == 1)
        #expect(songs[0].title == "Restored Song")

        let lists = try context.fetch(FetchDescriptor<SongsList>())
        #expect(lists.count == 1)
        #expect(lists[0].name == "Restored List")

        let links = try context.fetch(FetchDescriptor<SongsListData>())
        #expect(links.count == 1)
        #expect(links[0].songId == incomingSongId)
        #expect(links[0].songsList?.id == incomingListId)
    }

    @Test("restoring onto matching existing ids does not throw or duplicate")
    func restoreOntoMatchingIds() throws {
        let container = SwiftDataCoreServiceImpl(
            fileFactory: SwiftDataServiceFileFactoryImpl(),
            fileEncryptor: FileEncryptorImpl()
        ).previewContainer()
        let context = ModelContext(container)

        let song = HarmonicaSong.new()
        song.title = "Same Device Song"
        context.insert(song)

        let list = SongsList(name: "Same Device List")
        context.insert(list)
        let link = SongsListData(songsList: list, songId: song.id)
        context.insert(link)
        try context.save()

        let backupService = BackupServiceImpl()
        let exportedPayload = try backupService.makeBackupPayload(from: context)
        let encodedData = try backupService.encode(exportedPayload)
        let payload = try backupService.decode(encodedData)

        try backupService.restore(payload, into: context)

        let songs = try context.fetch(FetchDescriptor<HarmonicaSong>())
        #expect(songs.count == 1)
        #expect(songs[0].title == "Same Device Song")
        #expect(songs[0].id == song.id)

        let lists = try context.fetch(FetchDescriptor<SongsList>())
        #expect(lists.count == 1)
        #expect(lists[0].name == "Same Device List")
        #expect(lists[0].id == list.id)

        let links = try context.fetch(FetchDescriptor<SongsListData>())
        #expect(links.count == 1)
        #expect(links[0].songId == song.id)
        #expect(links[0].songsList?.id == list.id)
    }

    @Test("backup file type is declared in Info.plist as app-owned data with its own extension")
    func backupFileTypeDeclaration() {
        #expect(UTType.harmonicaBackup.preferredFilenameExtension == "hnbak")
        #expect(UTType.harmonicaBackup.conforms(to: .data))
        #expect(!UTType.harmonicaBackup.conforms(to: .json))
    }

    @Test("file name is the short prefix plus the export time")
    func fileName() throws {
        let exportedAt = Date(timeIntervalSince1970: 1_764_425_100) // 2025-11-29 14:05 UTC
        let payload = BackupPayload(songs: [], songsLists: [], songsListData: [], exportedAt: exportedAt)
        let utc = try #require(TimeZone(identifier: "UTC"))

        #expect(payload.fileName(timeZone: utc) == "harpnote-251129-1405")
    }

    @Test("decoding an unsupported future format version fails")
    func rejectsUnsupportedFormatVersion() throws {
        let backupService = BackupServiceImpl()
        let futureVersionJSON = """
        {"formatVersion":999,"exportedAt":"2026-01-01T00:00:00Z","songs":[],"songsLists":[],"songsListData":[]}
        """.utf8

        #expect(throws: BackupError.self) {
            try backupService.decode(Data(futureVersionJSON))
        }
    }
}
