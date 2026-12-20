//
//  HarmonicaLayoutNotesGrid.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 01.06.2025.
//

struct HarmonicaLayoutNotesGrid: Equatable {
    let holesRowIndex: Int
    let holesRange: ClosedRange<Int> = 1...10

    var rowsCount: Int { _notes.count }

    private let _notes: [[HarmonicaNote?]]
}

extension HarmonicaLayoutNotesGrid {
    subscript(row: Int, hole: Int) -> HarmonicaNote? {
        guard row >= 0, row < rowsCount, hole >= 0
        else { return nil }

        let column = _notes[row]
        guard hole <= column.count else { return nil }

        return column[hole - 1]
    }

    init(with notes: [HarmonicaNote]) {
        let groupedNotes = Array(Dictionary(grouping: notes, by: \.hole).values)

        let maxBlowNotesPerHole = groupedNotes
            .map { $0.filter { $0.direction == .blow }.count }
            .max() ?? 1

        let maxDrawNotesPerHole = groupedNotes
            .map { $0.filter { $0.direction == .draw }.count }
            .max() ?? 1

        let holeRange = 1...10
        let columns = holeRange.count
        let rows = maxBlowNotesPerHole + 1 + maxDrawNotesPerHole

        var grid = Array(repeating: [HarmonicaNote?](repeating: nil, count: columns), count: rows)

        for notes in groupedNotes {
            guard let hole = notes.first?.hole else { continue }

            let holeIndex = hole - 1
            let blowNotes = notes.filter { $0.direction == .blow }
            let drawNotes = notes.filter { $0.direction == .draw }

            let blowShift = maxBlowNotesPerHole - blowNotes.count
            for (index, note) in blowNotes.reversed().enumerated() {
                grid[blowShift + index][holeIndex] = note
            }

            let rowForHolesShift = 1
            let initialDrawIndex = maxBlowNotesPerHole + rowForHolesShift
            for (index, note) in drawNotes.enumerated() {
                grid[initialDrawIndex + index][holeIndex] = note
            }
        }

        let holesRowIndex = maxBlowNotesPerHole + 1
        self.init(holesRowIndex: holesRowIndex, _notes: grid)
    }
}

// MARK: - HarmonicaLayout
extension HarmonicaLayout {
    func layoutGrid(with configuration: HarmonicaLayoutConfiguration) -> HarmonicaLayoutNotesGrid {
        let notes = _notes(by: configuration)
        let notesGrid = HarmonicaLayoutNotesGrid(with: notes)
        return notesGrid
    }

    private func _notes(by configuration: HarmonicaLayoutConfiguration) -> [HarmonicaNote] {
        let notes = self.notes.filter { note in
            if note.technique == .overdraw || note.technique == .overblow {
                return configuration.isOverbandsOn
            } else if case .bend(let level) = note.technique {
                guard level <= configuration.bendsLevel else { return false }

                if level > .none {
                    if !configuration.isBlowBendsOn, note.direction == .blow {
                        return false
                    }
                    if !configuration.isDrawBendsOn, note.direction == .draw {
                        return false
                    }
                }
                return level <= configuration.bendsLevel
            }
            return true
        }
        return notes
    }
}
