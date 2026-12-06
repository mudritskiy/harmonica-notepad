import Foundation
import Observation
import SwiftData
import UniformTypeIdentifiers

@MainActor
@Observable
final class BackupRestoreViewModel {
    // MARK: - Dependencies
    private let _backupService: BackupService
    private let _modelContext: ModelContext
    private let _appNavigation: AppNavigationModel

    // MARK: - Properties
    var exportFileURL: URL?
    private(set) var exportFileName = Constants.Backup.fileNamePrefix
    var showAlert = false
    private(set) var alertInfo: AlertInfo = .empty
    var showRestoreConfirmation = false
    private(set) var restoreConfirmation: AlertInfo = .empty
    var incomingBackupFileURL: URL? { _appNavigation.incomingBackupFileURL }

    private var _pendingRestorePayload: BackupPayload?

    // MARK: - Init
    init(
        backupService: BackupService,
        modelContext: ModelContext,
        appNavigation: AppNavigationModel
    ) {
        _backupService = backupService
        _modelContext = modelContext
        _appNavigation = appNavigation
    }

    // MARK: - Actions
    func prepareExportFile() {
        do {
            let backupPayload = try _backupService.makeBackupPayload(from: _modelContext)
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
            restoreConfirmation = _makeRestoreConfirmation(
                onCancel: { [weak self] in self?._pendingRestorePayload = nil },
                onReplace: { [weak self] in self?._restorePendingBackup() }
            )
            showRestoreConfirmation = true
        } catch {
            _showError(error)
        }
    }

    func loadIncomingBackupFile() {
        guard let fileURL = _appNavigation.incomingBackupFileURL else { return }

        _appNavigation.incomingBackupFileURL = nil
        loadBackupForRestore(from: fileURL)
    }

    func reportFileOperationFailure(_ error: Error) {
        let isUserCancellation = (error as? CocoaError)?.code == .userCancelled
        guard !isUserCancellation else { return }

        _showError(error)
    }

    // MARK: - Private
    private func _restorePendingBackup() {
        guard let pendingPayload = _pendingRestorePayload else { return }

        _pendingRestorePayload = nil

        do {
            try _backupService.restore(pendingPayload, into: _modelContext)
            prepareExportFile()
            _resetNavigation()
        } catch {
            _showError(error)
        }
    }

    private func _resetNavigation() {
        _appNavigation.mainRouter.popToRoot()
        _appNavigation.songsLists.popToRoot()
        _appNavigation.favoriteRouter.popToRoot()
        _appNavigation.searchList.popToRoot()
        _appNavigation.selectedTab = .songs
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
        alertInfo = _makeBackupError(message: error.localizedDescription)
        showAlert = true
    }

    private func _makeRestoreConfirmation(
        onCancel: @escaping Action,
        onReplace: @escaping Action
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

    private func _makeBackupError(message: String) -> AlertInfo {
        AlertInfo(
            title: "Backup Error",
            message: message,
            buttons: [AlertButton("OK")]
        )
    }
}
