//
//  FileEncryptor.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 29.06.2025.
//

import Foundation

typealias FileEncryptorCompletion = @Sendable (Bool) -> Void

protocol FileEncryptor {
    func encryptFile(with url: URL, completion: FileEncryptorCompletion?)
}
