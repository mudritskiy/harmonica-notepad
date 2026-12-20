//
//  MelodyService.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 23.11.2025.
//

protocol MelodyService {
    func breakInRows(notes: [MelodyNote]) -> [MelodyRow]
    func parseNotes(from text: String, baseNotes: [HarmonicaNote]) -> [MelodyNote]
}
