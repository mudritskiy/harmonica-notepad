//
//  SongAdditionalData.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 12.04.2026.
//

import Foundation

nonisolated struct SongAdditionalData: Codable, Equatable, Hashable {
    private var _storage: [SongAdditionalKey: AnyCodable] = [:]

    mutating func set<T: Encodable>(_ value: T?, for key: SongAdditionalKey) {
        if let value {
            _storage[key] = AnyCodable(value)
        } else {
            _storage.removeValue(forKey: key)
        }
    }

    func get<T: Decodable>(for key: SongAdditionalKey) -> T? {
        _storage[key]?.value as? T
    }

    private enum CodingKeys: String, CodingKey {
        case _storage = "storage"
    }
}
