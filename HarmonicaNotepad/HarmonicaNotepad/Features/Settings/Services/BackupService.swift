//
//  BackupService.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation
import SwiftData

protocol BackupService {
    func makeBackupPayload(from context: ModelContext) throws -> BackupPayload
    func encode(_ payload: BackupPayload) throws -> Data
    func decode(_ data: Data) throws -> BackupPayload
    func restore(_ payload: BackupPayload, into context: ModelContext) throws
}
