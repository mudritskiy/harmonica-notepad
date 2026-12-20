//
//  SwiftDataServiceFileFactory.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import Foundation

protocol SwiftDataServiceFileFactory {
    func makeFile(name: String?) -> URL
}
