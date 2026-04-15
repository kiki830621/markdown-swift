import Foundation

/// Chainable, value-type builder for composing Markdown documents in memory.
///
/// `MarkdownBuilder` is a thin façade over `MarkdownWriter<StringOutput>` that exposes a
/// non-throwing, `Self`-returning API for ergonomic in-memory composition. Use it when
/// you want to assemble a Markdown document and pass it as a `String`. Use
/// `MarkdownWriter` directly when you need streaming output to a file or the surrounding
/// code already propagates throwing IO errors.
///
/// ```swift
/// let md = MarkdownBuilder()
///     .heading(level: 1, text: "Title")
///     .paragraph("Intro text.")
///     .table(headers: ["A", "B"], rows: [["1", "2"]])
///     .build()
/// ```
public struct MarkdownBuilder {
    private var writer: MarkdownWriter<StringOutput>

    public init() {
        self.writer = MarkdownWriter(output: StringOutput())
    }

    // MARK: - Block builders

    public func heading(level: Int, text: String) -> MarkdownBuilder {
        precondition((1...6).contains(level), "MarkdownBuilder.heading: level must be 1-6, got \(level)")
        var copy = self
        try! copy.writer.heading(text, level: level)
        return copy
    }

    public func paragraph(_ text: String) -> MarkdownBuilder {
        var copy = self
        try! copy.writer.paragraph(text)
        return copy
    }

    public func table(headers: [String], rows: [[String]]) -> MarkdownBuilder {
        precondition(!headers.isEmpty, "MarkdownBuilder.table: headers must not be empty")
        for (i, row) in rows.enumerated() {
            precondition(
                row.count == headers.count,
                "MarkdownBuilder.table: row \(i) has \(row.count) cells, expected \(headers.count)"
            )
        }
        var copy = self
        try! copy.writer.table(headers: headers, rows: rows)
        return copy
    }

    public func bulletList(_ items: [String]) -> MarkdownBuilder {
        guard !items.isEmpty else { return self }
        var copy = self
        for item in items {
            try! copy.writer.bulletItem(item)
        }
        try! copy.writer.endList()
        return copy
    }

    public func numberedList(_ items: [String]) -> MarkdownBuilder {
        guard !items.isEmpty else { return self }
        var copy = self
        for (index, item) in items.enumerated() {
            try! copy.writer.numberedItem(item, level: 0, number: index + 1)
        }
        try! copy.writer.endList()
        return copy
    }

    public func codeBlock(_ code: String, language: String? = nil) -> MarkdownBuilder {
        var copy = self
        try! copy.writer.codeBlock(code, language: language)
        return copy
    }

    // MARK: - Build

    public func build() -> String {
        writer.getOutput().content
    }
}
