//
//  MelodyNotesParser.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 19.03.2026.
//

protocol MelodyNotesParser {
    func parseNotes(from text: String, baseNotes: [HarmonicaNote]) -> [MelodyNote]
}
