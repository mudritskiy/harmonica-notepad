//
//  SwiftDataCoreService.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import SwiftData

protocol SwiftDataCoreService {
    func container() -> ModelContainer
    func previewContainer() -> ModelContainer
}
