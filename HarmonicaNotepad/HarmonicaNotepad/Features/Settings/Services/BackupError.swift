//
//  BackupError.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation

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
