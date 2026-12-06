//
//  FakeBackupService.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation
@testable import HarmonicaNotepad
import SwiftData

enum FakeBackupError: Error {
    case failed
}

final class FakeBackupService: BackupService {
    var payloadToDecode: BackupPayload?
    var restoreError: Error?
    private(set) var restoredPayloads: [BackupPayload] = []

    func makeBackupPayload(from context: ModelContext) throws -> BackupPayload {
        try BackupServiceImpl().makeBackupPayload(from: context)
    }

    func encode(_ payload: BackupPayload) throws -> Data {
        try BackupServiceImpl().encode(payload)
    }

    func decode(_ data: Data) throws -> BackupPayload {
        guard let payloadToDecode else { throw FakeBackupError.failed }
        return payloadToDecode
    }

    func restore(_ payload: BackupPayload, into context: ModelContext) throws {
        if let restoreError { throw restoreError }
        restoredPayloads.append(payload)
    }
}
