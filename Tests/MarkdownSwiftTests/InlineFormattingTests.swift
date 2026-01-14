import XCTest
@testable import MarkdownSwift

final class InlineFormattingTests: XCTestCase {
    // MARK: - Text Formatting

    func testBold() {
        XCTAssertEqual(MarkdownInline.bold("text"), "**text**")
    }

    func testBoldEmpty() {
        XCTAssertEqual(MarkdownInline.bold(""), "")
    }

    func testItalic() {
        XCTAssertEqual(MarkdownInline.italic("text"), "_text_")
    }

    func testItalicEmpty() {
        XCTAssertEqual(MarkdownInline.italic(""), "")
    }

    func testBoldItalic() {
        XCTAssertEqual(MarkdownInline.boldItalic("text"), "***text***")
    }

    func testStrikethrough() {
        XCTAssertEqual(MarkdownInline.strikethrough("text"), "~~text~~")
    }

    // MARK: - Code Spans

    func testCodeSimple() {
        XCTAssertEqual(MarkdownInline.code("let x = 1"), "`let x = 1`")
    }

    func testCodeWithBacktick() {
        // Text containing one backtick should be wrapped with two
        let result = MarkdownInline.code("use `code` here")
        XCTAssertTrue(result.hasPrefix("``"))
        XCTAssertTrue(result.hasSuffix("``"))
    }

    func testCodeWithMultipleBackticks() {
        // Text containing `` should be wrapped with ```
        let result = MarkdownInline.code("text with `` double")
        XCTAssertTrue(result.hasPrefix("```"))
        XCTAssertTrue(result.hasSuffix("```"))
    }

    func testCodeStartingWithBacktick() {
        // Should add space padding
        let result = MarkdownInline.code("`start")
        XCTAssertTrue(result.contains(" `start "))
    }

    // MARK: - Links

    func testLink() {
        let result = MarkdownInline.link("Click here", url: "https://example.com")
        XCTAssertEqual(result, "[Click here](https://example.com)")
    }

    func testLinkWithTitle() {
        let result = MarkdownInline.link("Click", url: "https://example.com", title: "Title")
        XCTAssertEqual(result, "[Click](https://example.com \"Title\")")
    }

    func testLinkWithSpecialChars() {
        let result = MarkdownInline.link("Click [here]", url: "https://example.com")
        XCTAssertTrue(result.contains("\\[here\\]"))
    }

    // MARK: - Images

    func testImage() {
        let result = MarkdownInline.image("Alt text", url: "image.png")
        XCTAssertEqual(result, "![Alt text](image.png)")
    }

    func testImageWithTitle() {
        let result = MarkdownInline.image("Alt", url: "img.png", title: "Description")
        XCTAssertEqual(result, "![Alt](img.png \"Description\")")
    }

    // MARK: - Footnotes

    func testFootnoteRef() {
        XCTAssertEqual(MarkdownInline.footnoteRef("1"), "[^1]")
        XCTAssertEqual(MarkdownInline.footnoteRef("note"), "[^note]")
    }

    // MARK: - Autolinks

    func testAutolink() {
        XCTAssertEqual(MarkdownInline.autolink("https://example.com"), "<https://example.com>")
    }

    func testEmailAutolink() {
        XCTAssertEqual(MarkdownInline.emailAutolink("user@example.com"), "<user@example.com>")
    }

    // MARK: - Line Breaks

    func testHardBreak() {
        XCTAssertEqual(MarkdownInline.hardBreak(), "  \n")
    }

    func testHardBreakBackslash() {
        XCTAssertEqual(MarkdownInline.hardBreakBackslash(), "\\\n")
    }

    // MARK: - HTML Entities

    func testHtmlEntity() {
        XCTAssertEqual(MarkdownInline.htmlEntity("amp"), "&amp;")
        XCTAssertEqual(MarkdownInline.htmlEntity("lt"), "&lt;")
        XCTAssertEqual(MarkdownInline.htmlEntity("nbsp"), "&nbsp;")
    }

    func testHtmlEntityConstants() {
        XCTAssertEqual(MarkdownInline.HTMLEntity.amp, "&amp;")
        XCTAssertEqual(MarkdownInline.HTMLEntity.lt, "&lt;")
        XCTAssertEqual(MarkdownInline.HTMLEntity.gt, "&gt;")
        XCTAssertEqual(MarkdownInline.HTMLEntity.quot, "&quot;")
        XCTAssertEqual(MarkdownInline.HTMLEntity.nbsp, "&nbsp;")
        XCTAssertEqual(MarkdownInline.HTMLEntity.copy, "&copy;")
    }

    // MARK: - Raw HTML

    func testRawHTML() {
        XCTAssertEqual(MarkdownInline.rawHTML("<br>"), "<br>")
        XCTAssertEqual(MarkdownInline.rawHTML("<span class=\"highlight\">"), "<span class=\"highlight\">")
    }

    // MARK: - Reference Links

    func testLinkRef() {
        XCTAssertEqual(MarkdownInline.linkRef("Click here", ref: "1"), "[Click here][1]")
    }

    func testLinkRefWithSpecialChars() {
        let result = MarkdownInline.linkRef("Click [here]", ref: "link")
        XCTAssertTrue(result.contains("\\[here\\]"))
    }

    func testLinkRefCollapsed() {
        XCTAssertEqual(MarkdownInline.linkRefCollapsed("example"), "[example][]")
    }

    func testLinkRefShortcut() {
        XCTAssertEqual(MarkdownInline.linkRefShortcut("example"), "[example]")
    }
}
