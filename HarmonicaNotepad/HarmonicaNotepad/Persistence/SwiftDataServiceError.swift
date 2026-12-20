//
//  SwiftDataServiceError.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

enum SwiftDataServiceError: Error {
    case noModelRegistered
    case failedToRecreateStore(storeError: Error, recreationError: Error)
}
