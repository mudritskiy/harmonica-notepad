//
//  String+Formatting.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 19.03.2026.
//

import Foundation

extension String {
    public func minimizingWhitespaces() -> String {
        guard !isEmpty else { return self }

        let pattern = "\\s{2,}"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return self }

        let range = NSRange(location: 0, length: utf16.count)
        let replacedString = regex.stringByReplacingMatches(
            in: self,
            options: [],
            range: range,
            withTemplate: .space
        )
        return replacedString
    }

    public func trimmingNewLines() -> String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public func replacedNewLinesWithOneNewLine() -> String {
        guard !isEmpty else { return self }

        let pattern = "\\n{2,}"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return self }

        let range = NSRange(location: 0, length: utf16.count)
        let replacedString = regex.stringByReplacingMatches(
            in: self,
            options: [],
            range: range,
            withTemplate: .newLine
        )
        return replacedString
    }
}
