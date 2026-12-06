import SwiftUI
import UniformTypeIdentifiers

struct BackupRestoreView: View {
    @State private var _viewModel = BackupRestoreViewModel()
    @Environment(\.modelContext) private var _modelContext
    @Environment(AppNavigationModel.self) private var _appNavigation
    @State private var _isSaveBackupDialogPresented = false
    @State private var _isRestoreFilePickerPresented = false

    private var _exportableBackupFile: ExportableBackupFile? {
        _viewModel.exportFileURL.map(ExportableBackupFile.init)
    }

    // MARK: - Render
    var body: some View {
        List {
            _exportSection()
            _restoreSection()
        }
        .navigationTitle("Backup & Restore")
        .onAppear {
            _viewModel.modelContext = _modelContext
            _viewModel.onRestoreCompleted = _resetNavigationAfterRestore
            _viewModel.prepareExportFile()
            _loadIncomingBackupFile()
        }
        .onChange(of: _appNavigation.incomingBackupFileURL) {
            _loadIncomingBackupFile()
        }
        .fileExporter(
            isPresented: $_isSaveBackupDialogPresented,
            item: _exportableBackupFile,
            contentTypes: [.harmonicaBackup],
            defaultFilename: _viewModel.exportFileName,
            onCompletion: _handleSaveBackupResult
        )
        .fileImporter(
            isPresented: $_isRestoreFilePickerPresented,
            allowedContentTypes: [.harmonicaBackup],
            onCompletion: _handleRestoreFileResult
        )
        .alertInfo(isPresented: $_viewModel.showRestoreConfirmation, _viewModel.restoreConfirmation)
        .alertInfo(isPresented: $_viewModel.showAlert, _viewModel.alertInfo)
    }

    // MARK: - Private
    private func _exportSection() -> some View {
        Section("Export") {
            if let exportableBackupFile = _exportableBackupFile {
                Button("Save Backup File") {
                    _isSaveBackupDialogPresented = true
                }

                ShareLink(
                    item: exportableBackupFile,
                    preview: SharePreview("Harmonica Notepad Backup")
                ) {
                    Text("Share Backup")
                }
            }
        }
    }

    private func _restoreSection() -> some View {
        Section("Restore") {
            Button("Restore from Backup…", role: .destructive) {
                _isRestoreFilePickerPresented = true
            }
        }
    }

    private func _handleSaveBackupResult(_ result: Result<URL, Error>) {
        if case .failure(let error) = result {
            _viewModel.reportFileOperationFailure(error)
        }
    }

    private func _handleRestoreFileResult(_ result: Result<URL, Error>) {
        switch result {
            case .success(let fileURL):
                _viewModel.loadBackupForRestore(from: fileURL)
            case .failure(let error):
                _viewModel.reportFileOperationFailure(error)
        }
    }

    private func _loadIncomingBackupFile() {
        guard let fileURL = _appNavigation.incomingBackupFileURL else { return }
        _appNavigation.incomingBackupFileURL = nil
        _viewModel.loadBackupForRestore(from: fileURL)
    }

    private func _resetNavigationAfterRestore() {
        _appNavigation.mainRouter.popToRoot()
        _appNavigation.songsLists.popToRoot()
        _appNavigation.favoriteRouter.popToRoot()
        _appNavigation.searchList.popToRoot()
        _appNavigation.selectedTab = .songs
    }
}

// `fileExporter` with a bare `URL` item saves an empty file; without `suggestedFileName` it crashes in
// `NSFileWrapper.setPreferredFilename` (both seen on the iOS 26.5 simulator).
private struct ExportableBackupFile: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .harmonicaBackup) { SentTransferredFile($0.url) }
            .suggestedFileName { $0.url.deletingPathExtension().lastPathComponent }
    }
}
