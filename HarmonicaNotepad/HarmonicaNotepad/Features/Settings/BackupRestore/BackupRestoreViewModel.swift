import Foundation
import Observation
import SwiftData
import UniformTypeIdentifiers

@MainActor
@Observable
final class BackupRestoreViewModel {
    // MARK: - Dependencies
    private let _backupService: BackupService

    // MARK: - Properties
    var modelContext: ModelContext?
    var exportFileURL: URL?
    private(set) var exportFileName = Constants.Backup.fileNamePrefix
    var onRestoreCompleted: (() -> Void)?
    var showAlert = false
    private(set) var alertInfo: AlertInfo = .empty()
    var showRestoreConfirmation = false
    private(set) var restoreConfirmation: AlertInfo = .empty()
    private var _pendingRestorePayload: BackupPayload?

    // MARK: - Init
    init(backupService: BackupService = BackupServiceImpl()) {
        _backupService = backupService
    }

    // MARK: - Actions
    func prepareExportFile() {
        guard let modelContext else { return }
        do {
            let backupPayload = try _backupService.makeBackupPayload(from: modelContext)
            let backupData = try _backupService.encode(backupPayload)
            exportFileName = backupPayload.fileName()
            exportFileURL = try _writeExportFile(data: backupData, fileName: exportFileName)
        } catch {
            _showError(error)
        }
    }

    func loadBackupForRestore(from fileURL: URL) {
        let didStartSecurityScopedAccess = fileURL.startAccessingSecurityScopedResource()
        defer {
            if didStartSecurityScopedAccess {
                fileURL.stopAccessingSecurityScopedResource()
            }
        }

        do {
            let backupData = try Data(contentsOf: fileURL)
            _pendingRestorePayload = try _backupService.decode(backupData)
            restoreConfirmation = .restoreConfirmation(
                onCancel: { [weak self] in self?._pendingRestorePayload = nil },
                onReplace: { [weak self] in self?._restorePendingBackup() }
            )
            showRestoreConfirmation = true
        } catch {
            _showError(error)
        }
    }

    func reportFileOperationFailure(_ error: Error) {
        let isUserCancellation = (error as? CocoaError)?.code == .userCancelled
        guard !isUserCancellation else { return }
        _showError(error)
    }

    // MARK: - Private
    private func _restorePendingBackup() {
        guard let modelContext, let pendingPayload = _pendingRestorePayload else { return }
        _pendingRestorePayload = nil

        do {
            try _backupService.restore(pendingPayload, into: modelContext)
            prepareExportFile()
            onRestoreCompleted?()
        } catch {
            _showError(error)
        }
    }

    private func _writeExportFile(data: Data, fileName: String) throws -> URL {
        if let previousFileURL = exportFileURL {
            try? FileManager.default.removeItem(at: previousFileURL)
        }
        let exportFileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(fileName, conformingTo: .harmonicaBackup)
        try data.write(to: exportFileURL, options: .atomic)
        return exportFileURL
    }

    private func _showError(_ error: Error) {
        alertInfo = .backupError(message: error.localizedDescription)
        showAlert = true
    }
}

// MARK: - Alerts
extension AlertInfo {
    fileprivate static func restoreConfirmation(
        onCancel: @escaping () -> Void,
        onReplace: @escaping () -> Void
    ) -> AlertInfo {
        AlertInfo(
            title: "Replace all songs and lists with this backup?",
            message: "This can't be undone.",
            buttons: [
                AlertButton("Cancel", role: .cancel, action: onCancel),
                AlertButton("Replace Everything", role: .destructive, action: onReplace)
            ]
        )
    }

    fileprivate static func backupError(message: String) -> AlertInfo {
        AlertInfo(
            title: "Backup Error",
            message: message,
            buttons: [AlertButton("OK")]
        )
    }
}
