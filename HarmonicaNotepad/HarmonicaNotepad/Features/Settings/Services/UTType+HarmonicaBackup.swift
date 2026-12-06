//
//  UTType+HarmonicaBackup.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

import UniformTypeIdentifiers

extension UTType {
    // Declared in Info.plist (UTExportedTypeDeclarations); the identifier must match it. The content is JSON, but the
    // type conforms to public.data, not public.json: with public.json, Files opens it in its own text viewer
    // instead of handing it to the app.
    nonisolated static let harmonicaBackup = UTType(exportedAs: "com.vmudrytskiy.harmonicanotepad.backup")
}
