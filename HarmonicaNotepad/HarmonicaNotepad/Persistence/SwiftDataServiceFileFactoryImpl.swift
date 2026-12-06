//
//  SwiftDataServiceFileFactoryImpl.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation

struct SwiftDataServiceFileFactoryImpl: SwiftDataServiceFileFactory {
    // MARK: - Properties
    private let _filePrefix = "swift_data"
    private let _fileExtension = "sqlite"
    private let _mainBundleName = "main"

    // MARK: - SwiftDataServiceFileFactory
    func makeFile(name: String? = nil) -> URL {
        let name: String = name ?? _mainBundleName
        let fileName = "\(_filePrefix)_\(name).\(_fileExtension)"
        return URL.documentsDirectory.appending(path: fileName)
    }
}
