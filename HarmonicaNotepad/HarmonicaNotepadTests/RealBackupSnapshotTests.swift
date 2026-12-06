import Foundation
@testable import HarmonicaNotepad
import MusicTheory
import SwiftData
import Testing

@Suite("Real backup snapshot")
struct RealBackupSnapshotTests {
    private static let _fixturePath = ProcessInfo.processInfo.environment["HARMONICA_BACKUP_FIXTURE"]

    @Test(
        "a real backup survives restore and export, and its content is dumped",
        .enabled(if: ProcessInfo.processInfo.environment["HARMONICA_BACKUP_FIXTURE"] != nil)
    )
    func restoreAndExport() throws {
        let path = try #require(Self._fixturePath)
        let backupService = BackupServiceImpl()
        let original = try backupService.decode(Data(contentsOf: URL(fileURLWithPath: path)))

        let context = ModelContext(SwiftDataCoreServiceImpl(
            fileFactory: SwiftDataServiceFileFactoryImpl(),
            fileEncryptor: FileEncryptorImpl()
        ).previewContainer())
        try backupService.restore(original, into: context)
        let exported = try backupService.makeBackupPayload(from: context)
        let reDecoded = try backupService.decode(backupService.encode(exported))

        #expect(!original.songs.isEmpty)
        #expect(_summary(reDecoded) == _summary(original))

        if let outPath = ProcessInfo.processInfo.environment["HARMONICA_SNAPSHOT_OUT"] {
            try _dump(reDecoded).write(toFile: outPath, atomically: true, encoding: .utf8)
        }
    }

    // MARK: - Private
    private func _summary(_ payload: BackupPayload) -> [String] {
        let songs = payload.songs.map { "song \($0.id)|\($0.title)|\($0.artist)|\($0.melody.notesWrapped.count)" }
        let lists = payload.songsLists.map { "list \($0.id)|\($0.name)" }
        let links = payload.songsListData.map { "link \($0.songsListId)|\($0.songId)" }
        return (songs + lists + links).sorted()
    }

    private func _dump(_ payload: BackupPayload) -> String {
        let listNames = Dictionary(uniqueKeysWithValues: payload.songsLists.map { ($0.id, $0.name) })
        let songBlocks = payload.songs.sorted { $0.id.uuidString < $1.id.uuidString }.map { song in
            let favorite: Bool? = song.additionalData.get(for: .isFavorite)
            let lists = payload.songsListData
                .filter { $0.songId == song.id }
                .compactMap { listNames[$0.songsListId] }
                .sorted()
            return [
                "song \(song.id)",
                "  title: \(song.title)",
                "  artist: \(song.artist)",
                "  key: \(song.melody.key)",
                "  favorite: \(favorite ?? false)",
                "  lists: \(lists.joined(separator: ", "))",
                "  stored notes: \(song.melody.notesWrapped.count), readable notes: \(song.melody.notes.count)",
                "  melody: \(_melodyText(song.melody.notes))"
            ].joined(separator: "\n")
        }
        return songBlocks.joined(separator: "\n") + "\n"
    }

    private func _melodyText(_ notes: [MelodyNote]) -> String {
        notes.map { note in
            switch note.type {
                case .normal: note.note.presentation
                case .silence: "_"
                case .newLine: "/"
            }
        }.joined(separator: " ")
    }
}
