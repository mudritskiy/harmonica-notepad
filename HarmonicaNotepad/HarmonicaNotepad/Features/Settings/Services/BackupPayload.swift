//
//  BackupPayload.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation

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
