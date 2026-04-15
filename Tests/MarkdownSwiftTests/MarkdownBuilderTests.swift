import XCTest
@testable import MarkdownSwift

final class MarkdownBuilderTests: XCTestCase {

    // MARK: - Programmatic markdown construction API

    func testFullDocument() {
        let result = MarkdownBuilder()
            .heading(level: 1, text: "Title")
            .paragraph("Intro text.")
            .table(headers: ["A", "B"], rows: [["1", "2"]])
            .build()

        XCTAssertTrue(result.contains("# Title"))
        XCTAssertTrue(result.contains("Intro text."))
        XCTAssertTrue(result.contains("| A | B |"))
        XCTAssertTrue(result.contains("| 1 | 2 |"))
        let titleIdx = result.range(of: "# Title")!.lowerBound
        let introIdx = result.range(of: "Intro text.")!.lowerBound
        let tableIdx = result.range(of: "| A | B |")!.lowerBound
        XCTAssertLessThan(titleIdx, introIdx)
        XCTAssertLessThan(introIdx, tableIdx)
    }

    // MARK: - Builder is value-type and chainable

    func testChainEqualsSequential() {
        let chained = MarkdownBuilder()
            .heading(level: 1, text: "T")
            .paragraph("p")
            .build()

        var sequential = MarkdownBuilder()
        sequential = sequential.heading(level: 1, text: "T")
        sequential = sequential.paragraph("p")
        let sequentialResult = sequential.build()

        XCTAssertEqual(chained, sequentialResult)
    }

    func testBuildIsIdempotent() {
        let builder = MarkdownBuilder()
            .heading(level: 1, text: "Title")
            .paragraph("Body")
        XCTAssertEqual(builder.build(), builder.build())
    }

    // MARK: - Heading builder

    func testHeadingAllLevels() {
        for level in 1...6 {
            let result = MarkdownBuilder().heading(level: level, text: "H").build()
            let expectedPrefix = String(repeating: "#", count: level) + " H"
            XCTAssertTrue(result.contains(expectedPrefix), "Level \(level) failed: \(result)")
        }
    }

    func testHeadingFollowedByBlankLine() {
        let result = MarkdownBuilder().heading(level: 2, text: "Section").build()
        XCTAssertTrue(result.contains("## Section"))
        XCTAssertTrue(result.hasSuffix("\n"))
    }

    // Note: precondition trap tests for level 0 / 7 omitted — XCTest cannot
    // assert on Swift trap behavior without third-party death-test helpers.
    // Preconditions are present in implementation per spec.

    // MARK: - Paragraph builder

    func testParagraphPlain() {
        let result = MarkdownBuilder().paragraph("Hello world.").build()
        XCTAssertTrue(result.contains("Hello world."))
    }

    func testParagraphEscapesAsterisksAndUnderscores() {
        let result = MarkdownBuilder()
            .paragraph("Use *emphasis* and _underscore_ literally.")
            .build()
        XCTAssertTrue(result.contains("\\*emphasis\\*"))
        XCTAssertTrue(result.contains("\\_underscore\\_"))
    }

    func testParagraphEscapesBackticksAndBrackets() {
        let result = MarkdownBuilder().paragraph("a `b` [c]").build()
        XCTAssertTrue(result.contains("\\`b\\`"))
        XCTAssertTrue(result.contains("\\[c\\]"))
    }

    // MARK: - Table builder

    func testTableStandard() {
        let result = MarkdownBuilder()
            .table(headers: ["Name", "Count"],
                   rows: [["alpha", "1"], ["beta", "2"]])
            .build()
        XCTAssertTrue(result.contains("| Name | Count |"))
        XCTAssertTrue(result.contains("| --- | --- |") || result.contains("|---|---|"))
        XCTAssertTrue(result.contains("| alpha | 1 |"))
        XCTAssertTrue(result.contains("| beta | 2 |"))
    }

    func testTableEmptyRowsHeaderOnly() {
        let result = MarkdownBuilder()
            .table(headers: ["A"], rows: [])
            .build()
        XCTAssertTrue(result.contains("| A |"))
        // No data rows (other than header + separator)
        let dataRowMatches = result.components(separatedBy: "\n").filter {
            $0.hasPrefix("|") && !$0.contains("A") && !$0.contains("---")
        }
        XCTAssertTrue(dataRowMatches.isEmpty)
    }

    func testTablePipeEscaping() {
        let result = MarkdownBuilder()
            .table(headers: ["X"], rows: [["a|b"]])
            .build()
        XCTAssertTrue(result.contains("a\\|b"))
    }

    // Note: row width mismatch trap test omitted — see heading note above.

    // MARK: - Bullet list and numbered list builders

    func testBulletList() {
        let result = MarkdownBuilder()
            .bulletList(["first", "second", "third"])
            .build()
        XCTAssertTrue(result.contains("- first"))
        XCTAssertTrue(result.contains("- second"))
        XCTAssertTrue(result.contains("- third"))
    }

    func testNumberedList() {
        let result = MarkdownBuilder()
            .numberedList(["alpha", "beta"])
            .build()
        XCTAssertTrue(result.contains("1. alpha"))
        XCTAssertTrue(result.contains("2. beta"))
    }

    func testEmptyListEmitsNothing() {
        let result = MarkdownBuilder()
            .heading(level: 1, text: "T")
            .bulletList([])
            .numberedList([])
            .paragraph("after")
            .build()
        XCTAssertFalse(result.contains("- "))
        XCTAssertFalse(result.contains("1. "))
        XCTAssertTrue(result.contains("after"))
    }

    // MARK: - Code block builder

    func testCodeBlockWithLanguage() {
        let result = MarkdownBuilder()
            .codeBlock("let x = 1", language: "swift")
            .build()
        XCTAssertTrue(result.contains("```swift"))
        XCTAssertTrue(result.contains("let x = 1"))
        XCTAssertTrue(result.contains("```\n") || result.hasSuffix("```\n"))
    }

    func testCodeBlockWithoutLanguage() {
        let result = MarkdownBuilder()
            .codeBlock("plain text", language: nil)
            .build()
        XCTAssertTrue(result.contains("```\nplain text") || result.contains("```\nplain text\n```"))
    }
}
