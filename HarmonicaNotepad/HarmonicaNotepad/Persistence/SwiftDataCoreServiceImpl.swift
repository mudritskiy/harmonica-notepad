//
//  SwiftDataCoreServiceImpl.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 29.06.2025.
//

import Foundation
import SwiftData

final class SwiftDataCoreServiceImpl: SwiftDataCoreService {
    // MARK: - Dependencies
    private let _fileFactory: SwiftDataServiceFileFactory
    private let _fileEncryptor: FileEncryptor

    // MARK: - Properties
    private var _cachedContainer: ModelContainer?
    private var _cachedConfiguration: ModelConfiguration?
    private let _models: [any PersistentModel.Type] = [
        HarmonicaSong.self,
        SongsList.self,
        SongsListData.self
    ]

    // MARK: - Init
    init(
        fileFactory: SwiftDataServiceFileFactory,
        fileEncryptor: FileEncryptor
    ) {
        _fileFactory = fileFactory
        _fileEncryptor = fileEncryptor
    }

    // MARK: - SwiftDataCoreService
    func container() -> ModelContainer {
        do {
            return try _container()
        } catch {
            fatalError("Could not configure the container: \(error)")
        }
    }

    func previewContainer() -> ModelContainer {
        do {
            let schema = try _schema()
            let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: schema, configurations: [configuration])
            return container
        } catch {
            fatalError("Could not configure preview container: \(error)")
        }
    }

    // MARK: - Reset
    func resetContainer() {
        _cachedContainer = nil
        let customURL = _fileFactory.makeFile(name: nil)
        _removeOldStoreFiles(at: customURL)
    }

    // MARK: - Private
    private func _container() throws(SwiftDataServiceError) -> ModelContainer {
        if let container = _cachedContainer {
            return container
        }

        let schema = try _schema()
        let url = _fileFactory.makeFile(name: nil)

        let configuration: ModelConfiguration
        if let cachedConfiguration = _cachedConfiguration {
            configuration = cachedConfiguration
        } else {
            // iCloud sync would pass `cloudKitDatabase:` here; models must first drop `@Attribute(.unique)`
            // and get defaults/optional relationships.
            configuration = ModelConfiguration(schema: schema, url: url, allowsSave: true)
            _cachedConfiguration = configuration
        }

        let newContainer: ModelContainer
        do {
            newContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch let storeError {
            do {
                _removeOldStoreFiles(at: url)
                newContainer = try ModelContainer(for: schema, configurations: [configuration])
            } catch let recreationError {
                throw SwiftDataServiceError.failedToRecreateStore(
                    storeError: storeError,
                    recreationError: recreationError
                )
            }
        }

        _cachedContainer = newContainer
        return newContainer
    }

    private func _schema() throws(SwiftDataServiceError) -> Schema {
        guard !_models.isEmpty else {
            throw SwiftDataServiceError.noModelRegistered
        }

        let schema = Schema(_models)
        return schema
    }

    private func _removeOldStoreFiles(at url: URL) {
        try? FileManager.default.removeItem(at: url)
        try? FileManager.default.removeItem(at: url.appendingPathExtension("shm"))
        try? FileManager.default.removeItem(at: url.appendingPathExtension("wal"))
    }
}
