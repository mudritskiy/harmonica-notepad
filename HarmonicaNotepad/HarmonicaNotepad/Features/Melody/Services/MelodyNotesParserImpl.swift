//
//  MelodyNotesParserImpl.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrytskyi on 06.12.2026.
//

struct MelodyNotesParserImpl: MelodyNotesParser {
    func parseNotes(from text: String, baseNotes: [HarmonicaNote]) -> [MelodyNote] {
        let normalizedText = _parseText(text)
        let notes = _parseNotes(from: normalizedText, baseNotes: baseNotes)
        return notes
    }

    // MARK: - Private
    private func _parseText(_ text: String) -> [String] {
        let allowedSymbols = String.degree + String.apostrophe + String.minus + String.newLine
        let parsedText = text
            .replacingOccurrences(of: String.star, with: String.degree)
            .filter { char in
                char.isNumber || allowedSymbols.contains(char)
            }
            .replacedNewLinesWithOneNewLine()
            .minimizingWhitespaces()
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let parseSegments = _parseSegments(parsedText)
        return parseSegments
    }

    private func _parseSegments(_ text: String) -> [String] {
        var result: [String] = []
        var current = String.empty
        var dashPending = false

        func commitCurrent() {
            if !current.isEmpty {
                if current.contains(where: \.isNumber) {
                    result.append(current)
                }
                current = .empty
            }
        }

        for char in text {
            if char == "\n" {
                commitCurrent()
                result.append(String(char))
                dashPending = false
            } else if char == "-" {
                commitCurrent()
                current = "-"
                dashPending = true
            } else if char == "0", current == "1" || current == "-1" {
                current.append(char)
            } else if char.isNumber {
                if dashPending {
                    current.append(char)
                    dashPending = false
                } else {
                    commitCurrent()
                    current = String(char)
                }
            } else {
                current.append(char)
                dashPending = false
            }
        }

        commitCurrent()

        if let startIndex = result.firstIndex(where: { $0 != .newLine }),
           let endIndex = result.lastIndex(where: { $0 != .newLine }) {
            result = Array(result[startIndex...endIndex])
        } else {
            result = []
        }

        return result
    }

    private func _parseNotes(from items: [String], baseNotes: [HarmonicaNote]) -> [MelodyNote] {
        var result: [MelodyNote] = []
        items.forEach { item in
            if item == .newLine {
                result.append(.newLine)
            } else if let note = _parseNote(item, baseNotes: baseNotes) {
                result.append(note)
            }
        }
        return result
    }

    private func _parseNote(_ text: String, baseNotes: [HarmonicaNote]) -> MelodyNote? {
        var remaining = text

        let direction = _direction(from: &remaining)
        guard let hole = _hole(from: &remaining),
              let technique = _technique(from: remaining, direction: direction),
              let harmonicaNote = baseNotes.first(where: {
                  $0.hole == hole &&
                      $0.direction == direction &&
                      $0.technique == technique
              })
        else { return nil }

        return MelodyNote(type: .normal, note: harmonicaNote)
    }

    private func _direction(from text: inout String) -> BreathDirection {
        if text.hasPrefix(String.minus) {
            text = String(text.dropFirst())
            return .draw
        } else {
            return .blow
        }
    }

    private func _hole(from text: inout String) -> Int? {
        let digits = text.prefix { $0.isNumber }
        guard let hole = Int(digits) else { return nil }

        text = String(text.dropFirst(digits.count))
        return hole
    }

    private func _technique(from text: String, direction: BreathDirection) -> NoteTechnique? {
        if text.hasPrefix(String.degree) {
            return direction == .blow ? .overblow : .overdraw
        }

        let apostrophes = min(text.prefix { $0 == "'" }.count, 3)

        guard apostrophes > 0 else { return .natural }

        return NoteTechnique.BendLevel(rawValue: apostrophes).map { .bend($0) }
    }
}
