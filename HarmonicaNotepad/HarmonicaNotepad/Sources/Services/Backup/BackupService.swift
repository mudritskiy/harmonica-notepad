import Foundation
import SwiftData

enum BackupError: Error, LocalizedError {
    case unsupportedFormatVersion(Int)
    case encodingFailed
    case decodingFailed

    var errorDescription: String? {
        switch self {
            case .unsupportedFormatVersion(let version):
                "This backup was made with a newer app version (format \(version)) and can't be restored here."
            case .encodingFailed:
                "Could not create the backup file."
            case .decodingFailed:
                "This file isn't a valid Harmonica Notepad backup."
        }
    }
}

protocol BackupService {
    func makeBackupPayload(from context: ModelContext) throws -> BackupPayload
    func encode(_ payload: BackupPayload) throws -> Data
    func decode(_ data: Data) throws -> BackupPayload
    func restore(_ payload: BackupPayload, into context: ModelContext) throws
}

struct BackupServiceImpl: BackupService {
    // MARK: - Properties
    // Millisecond precision keeps same-second `addedDate` ordering intact; plain ISO 8601 is still accepted on decode.
    private let _iso8601WithMillisecondsStyle = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
    private let _iso8601Style = Date.ISO8601FormatStyle()

    // MARK: - BackupService
    func makeBackupPayload(from context: ModelContext) throws -> BackupPayload {
        let songs = try context.fetch(FetchDescriptor<HarmonicaSong>())
        let songsLists = try context.fetch(FetchDescriptor<SongsList>())
        let songsListData = try context.fetch(FetchDescriptor<SongsListData>())

        return BackupPayload(
            songs: songs.map(_makeSongBackup),
            songsLists: songsLists.map(_makeSongsListBackup),
            songsListData: songsListData.compactMap(_makeSongsListDataBackup),
            exportedAt: .now
        )
    }

    func encode(_ payload: BackupPayload) throws -> Data {
        let jsonEncoder = _makeJSONEncoder()
        guard let encodedData = try? jsonEncoder.encode(payload) else {
            throw BackupError.encodingFailed
        }
        return encodedData
    }

    func decode(_ data: Data) throws -> BackupPayload {
        let jsonDecoder = _makeJSONDecoder()
        guard let payload = try? jsonDecoder.decode(BackupPayload.self, from: data) else {
            throw BackupError.decodingFailed
        }

        switch payload.formatVersion {
            case 1...BackupPayload.currentFormatVersion:
                return payload
            case ...0:
                throw BackupError.decodingFailed
            default:
                throw BackupError.unsupportedFormatVersion(payload.formatVersion)
        }
    }

    func restore(_ payload: BackupPayload, into context: ModelContext) throws {
        do {
            try _deleteAll(SongsListData.self, in: context)
            try _deleteAll(SongsList.self, in: context)
            try _deleteAll(HarmonicaSong.self, in: context)

            _insertSongs(from: payload.songs, into: context)
            let listsById = _insertSongsLists(from: payload.songsLists, into: context)
            _insertSongsListData(from: payload.songsListData, listsById: listsById, into: context)

            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    // MARK: - Private
    private func _makeSongBackup(from song: HarmonicaSong) -> SongBackup {
        SongBackup(
            id: song.id,
            title: song.title,
            artist: song.artist,
            comments: song.comments,
            melody: song.melody,
            additionalData: song.extra
        )
    }

    private func _makeSongsListBackup(from list: SongsList) -> SongsListBackup {
        SongsListBackup(
            id: list.id,
            createdDate: list.createdDate,
            name: list.name,
            color: list.color,
            comment: list.comment,
            isDefault: list.isDefault
        )
    }

    private func _makeSongsListDataBackup(from link: SongsListData) -> SongsListDataBackup? {
        guard let listId = link.songsList?.id else { return nil }
        return SongsListDataBackup(
            id: link.id,
            songsListId: listId,
            songId: link.songId,
            addedDate: link.addedDate
        )
    }

    private func _makeJSONEncoder() -> JSONEncoder {
        let jsonEncoder = JSONEncoder()
        jsonEncoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        jsonEncoder.dateEncodingStrategy = .custom { date, dateEncoder in
            var dateContainer = dateEncoder.singleValueContainer()
            let dateString = _iso8601WithMillisecondsStyle.format(date)
            try dateContainer.encode(dateString)
        }
        return jsonEncoder
    }

    private func _makeJSONDecoder() -> JSONDecoder {
        let jsonDecoder = JSONDecoder()
        jsonDecoder.dateDecodingStrategy = .custom { dateDecoder in
            let dateString = try dateDecoder.singleValueContainer().decode(String.self)
            if let date = try? _iso8601WithMillisecondsStyle.parse(dateString) { return date }
            if let date = try? _iso8601Style.parse(dateString) { return date }
            let errorContext = DecodingError.Context(
                codingPath: dateDecoder.codingPath,
                debugDescription: "Invalid date: \(dateString)"
            )
            throw DecodingError.dataCorrupted(errorContext)
        }
        return jsonDecoder
    }

    private func _deleteAll<Model: PersistentModel>(_ modelType: Model.Type, in context: ModelContext) throws {
        let models = try context.fetch(FetchDescriptor<Model>())
        models.forEach { context.delete($0) }
    }

    private func _insertSongs(from songBackups: [SongBackup], into context: ModelContext) {
        for songBackup in songBackups {
            let song = HarmonicaSong(
                id: songBackup.id,
                title: songBackup.title,
                artist: songBackup.artist,
                comments: songBackup.comments,
                melody: songBackup.melody
            )
            song.extra = songBackup.additionalData
            context.insert(song)
        }
    }

    private func _insertSongsLists(
        from listBackups: [SongsListBackup],
        into context: ModelContext
    ) -> [SongsListId: SongsList] {
        var listsById: [SongsListId: SongsList] = [:]
        for listBackup in listBackups {
            let list = SongsList(
                name: listBackup.name,
                color: listBackup.color,
                comment: listBackup.comment,
                isDefault: listBackup.isDefault
            )
            list.id = listBackup.id
            list.createdDate = listBackup.createdDate
            listsById[listBackup.id] = list
            context.insert(list)
        }
        return listsById
    }

    private func _insertSongsListData(
        from linkBackups: [SongsListDataBackup],
        listsById: [SongsListId: SongsList],
        into context: ModelContext
    ) {
        for linkBackup in linkBackups {
            guard let list = listsById[linkBackup.songsListId] else { continue }
            let link = SongsListData(songsList: list, songId: linkBackup.songId, addedDate: linkBackup.addedDate)
            context.insert(link)
        }
    }
}
