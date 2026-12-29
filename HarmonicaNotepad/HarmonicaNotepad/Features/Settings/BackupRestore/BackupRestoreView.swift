import SwiftUI
import UniformTypeIdentifiers

struct BackupRestoreView: View {
    // MARK: - Properties
    @State private var _viewModel: BackupRestoreViewModel
    @State private var _isSaveBackupDialogPresented = false
    @State private var _isRestoreFilePickerPresented = false

    private var _exportableBackupFile: ExportableBackupFile? {
        _viewModel.exportFileURL.map(ExportableBackupFile.init)
    }

    // MARK: - Init
    init(viewModel: BackupRestoreViewModel) {
        __viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List {
            _exportSection()
            _restoreSection()
        }
        .scrollContentBackground(.hidden)
        .readableWidth()
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Backup & Restore")
        .onAppear {
            _viewModel.prepareExportFile()
            _viewModel.loadIncomingBackupFile()
        }
        .onChange(of: _viewModel.incomingBackupFileURL) {
            _viewModel.loadIncomingBackupFile()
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
}
