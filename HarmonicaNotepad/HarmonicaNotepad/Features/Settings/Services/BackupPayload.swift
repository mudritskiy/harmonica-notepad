import Foundation
import UniformTypeIdentifiers

extension UTType {
    // Declared in Info.plist (UTExportedTypeDeclarations); the identifier must match it. The content is JSON, but the
    // type conforms to public.data, not public.json: with public.json, Files opens it in its own text viewer
    // instead of handing it to the app.
    nonisolated static let harmonicaBackup = UTType(exportedAs: "com.vmudrytskiy.harmonicanotepad.backup")
}

struct BackupPayload: Codable {
    static let currentFormatVersion = 1

    let formatVersion: Int
    let exportedAt: Date
    let songs: [SongBackup]
    let songsLists: [SongsListBackup]
    let songsListData: [SongsListDataBackup]
}

extension BackupPayload {
    // `harpnote-<yyMMdd-HHmm>`, short enough for the Files grid to show it untruncated.
    func fileName(timeZone: TimeZone = .current) -> String {
        let hour = Date.FormatStyle.Symbol.VerbatimHour.twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)
        let dateStyle = Date.VerbatimFormatStyle(
            format: "\(year: .twoDigits)\(month: .twoDigits)\(day: .twoDigits)-\(hour: hour)\(minute: .twoDigits)",
            timeZone: timeZone,
            calendar: Calendar(identifier: .gregorian)
        )
        let datePart = exportedAt.formatted(dateStyle)
        return "\(Constants.Backup.fileNamePrefix)-\(datePart)"
    }

    init(
        songs: [SongBackup],
        songsLists: [SongsListBackup],
        songsListData: [SongsListDataBackup],
        exportedAt: Date
    ) {
        self.init(
            formatVersion: Self.currentFormatVersion,
            exportedAt: exportedAt,
            songs: songs,
            songsLists: songsLists,
            songsListData: songsListData
        )
    }
}

struct SongBackup: Codable {
    let id: SongId
    let title: String
    let artist: String
    let comments: String
    let melody: MelodyWrapper
    let additionalData: SongAdditionalData
}

struct SongsListBackup: Codable {
    let id: SongsListId
    let createdDate: Date
    let name: String
    let color: String
    let comment: String
    let isDefault: Bool
}

struct SongsListDataBackup: Codable {
    let id: SongsListDataId
    let songsListId: SongsListId
    let songId: SongId
    let addedDate: Date
}
