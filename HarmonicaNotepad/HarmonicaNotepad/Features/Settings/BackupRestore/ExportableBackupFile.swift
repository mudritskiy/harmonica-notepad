//
//  ExportableBackupFile.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftUI
import UniformTypeIdentifiers

// `fileExporter` with a bare `URL` item saves an empty file; without `suggestedFileName` it crashes in
// `NSFileWrapper.setPreferredFilename` (both seen on the iOS 26.5 simulator).
struct ExportableBackupFile: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .harmonicaBackup) { SentTransferredFile($0.url) }
            .suggestedFileName { $0.url.deletingPathExtension().lastPathComponent }
    }
}
