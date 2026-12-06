//
//  BackupRestoreViewModelTests.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation
@testable import HarmonicaNotepad
import SwiftData
import Testing

@Suite("BackupRestoreViewModel")
struct BackupRestoreViewModelTests {
    private let _container = Preview().container

    @Test("prepareExportFile writes the backup file and names it with the prefix")
    func prepareExportFile() throws {
        let viewModel = _makeViewModel().viewModel

        viewModel.prepareExportFile()

        let url = try #require(viewModel.exportFileURL)
        #expect(FileManager.default.fileExists(atPath: url.path))
        #expect(viewModel.exportFileName.hasPrefix(Constants.Backup.fileNamePrefix))
        #expect(viewModel.exportFileName == url.deletingPathExtension().lastPathComponent)
        try? FileManager.default.removeItem(at: url)
    }

    @Test("loading a decodable file asks for confirmation")
    func loadAsksConfirmation() throws {
        let (viewModel, _) = try _makeViewModelWithPayload()
        let fileURL = try _makeTempFile()

        viewModel.loadBackupForRestore(from: fileURL)

        #expect(viewModel.showRestoreConfirmation)
        #expect(viewModel.restoreConfirmation.title == "Replace all songs and lists with this backup?")
        try? FileManager.default.removeItem(at: fileURL)
    }

    @Test("Replace Everything restores the payload and reports completion")
    func replaceEverything() throws {
        let (viewModel, service) = try _makeViewModelWithPayload()
        let fileURL = try _makeTempFile()
        var completionCount = 0
        viewModel.onRestoreCompleted = { completionCount += 1 }
        viewModel.loadBackupForRestore(from: fileURL)

        let replace = try #require(viewModel.restoreConfirmation.buttons.first { $0.title == "Replace Everything" })
        replace.action()

        #expect(service.restoredPayloads.count == 1)
        #expect(completionCount == 1)
        try? FileManager.default.removeItem(at: fileURL)
        if let exportFileURL = viewModel.exportFileURL {
            try? FileManager.default.removeItem(at: exportFileURL)
        }
    }

    @Test("Cancel restores nothing")
    func cancel() throws {
        let (viewModel, service) = try _makeViewModelWithPayload()
        let fileURL = try _makeTempFile()
        var completionCount = 0
        viewModel.onRestoreCompleted = { completionCount += 1 }
        viewModel.loadBackupForRestore(from: fileURL)

        let cancel = try #require(viewModel.restoreConfirmation.buttons.first { $0.title == "Cancel" })
        cancel.action()
        let replace = try #require(viewModel.restoreConfirmation.buttons.first { $0.title == "Replace Everything" })
        replace.action()

        #expect(service.restoredPayloads.isEmpty)
        #expect(completionCount == 0)
        try? FileManager.default.removeItem(at: fileURL)
    }

    @Test("loading a file that cannot be decoded shows a backup error")
    func loadFailure() throws {
        let (viewModel, _) = _makeViewModel()
        let fileURL = try _makeTempFile()

        viewModel.loadBackupForRestore(from: fileURL)

        #expect(viewModel.showAlert)
        #expect(viewModel.alertInfo.title == "Backup Error")
        #expect(!viewModel.showRestoreConfirmation)
        try? FileManager.default.removeItem(at: fileURL)
    }

    @Test("a user cancellation is not reported, other file errors are")
    func fileOperationFailure() {
        let viewModel = _makeViewModel().viewModel

        viewModel.reportFileOperationFailure(CocoaError(.userCancelled))
        #expect(!viewModel.showAlert)

        viewModel.reportFileOperationFailure(CocoaError(.fileReadNoPermission))
        #expect(viewModel.showAlert)
    }

    // MARK: - Private
    private func _makeViewModel() -> (viewModel: BackupRestoreViewModel, service: FakeBackupService) {
        let service = FakeBackupService()
        let viewModel = BackupRestoreViewModel(backupService: service, modelContext: _container.mainContext)
        return (viewModel, service)
    }

    private func _makeViewModelWithPayload() throws -> (viewModel: BackupRestoreViewModel, service: FakeBackupService) {
        let (viewModel, service) = _makeViewModel()
        let context = _container.mainContext
        context.insert(Preview().sampleSong())
        try context.save()
        service.payloadToDecode = try BackupServiceImpl().makeBackupPayload(from: context)
        return (viewModel, service)
    }

    private func _makeTempFile() throws -> URL {
        let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try Data("backup".utf8).write(to: fileURL)
        return fileURL
    }
}
