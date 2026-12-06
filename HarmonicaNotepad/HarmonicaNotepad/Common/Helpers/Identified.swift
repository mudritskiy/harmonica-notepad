//
//  Identified.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 01.07.2025.
//

struct Identified<Owner>: Hashable, Equatable, Codable {
    // MARK: - Properties
    let rawValue: String

    // MARK: - Init
    init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}
