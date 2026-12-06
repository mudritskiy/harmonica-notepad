import Testing
@testable import HarmonicaNotepad

@Suite("Text cleanup")
struct TextCleanupTests {
    @Test("runs of whitespace shrink to one space")
    func minimizingWhitespaces() {
        #expect("a   b \n\n c".minimizingWhitespaces() == "a b c")
        #expect("a b".minimizingWhitespaces() == "a b")
        #expect("".minimizingWhitespaces() == "")
    }

    @Test("spaces and new lines are trimmed from both ends")
    func trimmingNewLines() {
        #expect("\n  4 -4 \n".trimmingNewLines() == "4 -4")
        #expect("".trimmingNewLines() == "")
    }

    @Test("several new lines in a row become one")
    func replacedNewLinesWithOneNewLine() {
        #expect("4\n\n\n-4".replacedNewLinesWithOneNewLine() == "4\n-4")
        #expect("4\n-4".replacedNewLinesWithOneNewLine() == "4\n-4")
        #expect("".replacedNewLinesWithOneNewLine() == "")
    }
}
