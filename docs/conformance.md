# markdown-swift 規範符合度

本文件對照 CommonMark 0.31.2 和 GFM 規範，列出 markdown-swift 的實作狀態。

## 符合度概覽

| 規範 | 已實作 | 未實作 | 符合度 |
|------|--------|--------|--------|
| CommonMark Block | 11/12 | 1 | 92% |
| CommonMark Inline | 10/11 | 1 | 91% |
| GFM Extensions | 4/5 | 1 | 80% |

---

## CommonMark Block Elements

| 元素 | 規範章節 | 狀態 | API | 備註 |
|------|----------|------|-----|------|
| Thematic breaks | 4.1 | ✅ | `horizontalRule()` | 輸出 `---` |
| ATX headings | 4.2 | ✅ | `heading(_:level:)` | `#` 到 `######` |
| Setext headings | 4.3 | ✅ | `setextHeading(_:level:)` | `===` 和 `---` 底線 |
| Indented code blocks | 4.4 | ✅ | `indentedCodeBlock(_:)` | 4 空格縮進 |
| Fenced code blocks | 4.5 | ✅ | `codeBlock(_:language:)` | 支援語言標記 |
| HTML blocks | 4.6 | ✅ | `raw(_:)` | 可輸出任意 HTML |
| Link reference definitions | 4.7 | ✅ | `linkReference(id:url:title:)` | `[ref]: url` 格式 |
| Paragraphs | 4.8 | ✅ | `paragraph(_:)` | 自動跳脫 |
| Blank lines | 4.9 | ✅ | 自動處理 | `needsBlankLine` 追蹤 |
| Block quotes | 5.1 | ✅ | `blockquote(_:)` | 支援多行 |
| List items | 5.2 | ✅ | `bulletItem()` / `numberedItem()` | 支援巢狀 |
| Lists | 5.3 | ✅ | 同上 | `endList()` 結束 |

---

## CommonMark Inline Elements

| 元素 | 規範章節 | 狀態 | API | 備註 |
|------|----------|------|-----|------|
| Backslash escapes | 6.1 | ✅ | `MarkdownEscaping.escape()` | 自動跳脫 |
| Entity references | 6.2 | ✅ | `MarkdownInline.htmlEntity()` | `&amp;` 等 HTML 實體 |
| Code spans | 6.3 | ✅ | `MarkdownInline.code()` | 智慧處理反引號 |
| Emphasis | 6.4 | ✅ | `italic()` / `bold()` / `boldItalic()` | `_` 和 `**` |
| Links | 6.5 | ✅ | `link(_:url:)` | 支援 title |
| Images | 6.6 | ✅ | `image(_:url:)` | 支援 title |
| Autolinks | 6.7 | ✅ | `MarkdownInline.autolink()` | `<url>` 格式 |
| Raw HTML | 6.8 | ✅ | `MarkdownInline.rawHTML()` | 行內 HTML |
| Hard line breaks | 6.9 | ✅ | `MarkdownInline.hardBreak()` | `  \n` 或 `\` |
| Soft line breaks | 6.10 | ⚠️ | 直接輸出 `\n` | 由用戶控制 |
| Textual content | 6.11 | ✅ | 自動處理 | - |

---

## GFM Extensions

| 元素 | 規範章節 | 狀態 | API | 備註 |
|------|----------|------|-----|------|
| Tables | 4.10 | ✅ | `table(headers:rows:alignment:)` | 支援對齊 |
| Strikethrough | 6.5 | ✅ | `MarkdownInline.strikethrough()` | `~~text~~` |
| Autolinks (extended) | 6.9 | ⚠️ | - | `www.` 自動連結需解析器支援 |
| Task list items | 5.3 | ✅ | `taskItem(_:checked:level:)` | `- [ ]` / `- [x]` |
| Disallowed HTML | 6.11 | N/A | - | 過濾而非生成 |

---

## 額外功能（非規範）

| 功能 | 狀態 | API | 備註 |
|------|------|-----|------|
| Footnotes | ✅ | `footnote(id:text:)` / `footnoteRef()` | 常見擴展 |
| Raw output | ✅ | `raw(_:)` | 不跳脫直接輸出 |
| Reference links | ✅ | `linkRef()` / `linkRefCollapsed()` / `linkRefShortcut()` | 引用式連結 |
| HTML entity constants | ✅ | `MarkdownInline.HTMLEntity.*` | 常用實體常數 |

---

## API 對照表

### Block Elements → MarkdownWriter

```swift
// 標題
writer.heading("Title", level: 1)              // # Title
writer.setextHeading("Title", level: 1)        // Title\n=====

// 段落
writer.paragraph("Text")                       // Text\n\n

// 清單
writer.bulletItem("Item")                      // - Item
writer.bulletItem("Nested", level: 1)          //   - Nested
writer.numberedItem("First")                   // 1. First
writer.taskItem("Todo", checked: false)        // - [ ] Todo
writer.taskItem("Done", checked: true)         // - [x] Done
writer.endList()

// 程式碼
writer.codeBlock("let x = 1", language: "swift")
writer.indentedCodeBlock("let x = 1")          //     let x = 1

// 引用
writer.blockquote("Quote")                     // > Quote

// 分隔線
writer.horizontalRule()                        // ---

// 表格
writer.table(
    headers: ["A", "B"],
    rows: [["1", "2"]],
    alignment: [.left, .right]
)

// 連結引用定義
writer.linkReference(id: "ref", url: "https://example.com", title: "Title")
// [ref]: https://example.com "Title"

// 註腳
writer.footnote(id: "1", text: "Note")         // [^1]: Note
```

### Inline Elements → MarkdownInline

```swift
// 文字格式
MarkdownInline.bold("text")                    // **text**
MarkdownInline.italic("text")                  // _text_
MarkdownInline.boldItalic("text")              // ***text***
MarkdownInline.strikethrough("text")           // ~~text~~
MarkdownInline.code("code")                    // `code`

// 連結和圖片
MarkdownInline.link("text", url: "url")        // [text](url)
MarkdownInline.image("alt", url: "url")        // ![alt](url)
MarkdownInline.linkRef("text", ref: "1")       // [text][1]
MarkdownInline.linkRefCollapsed("ref")         // [ref][]
MarkdownInline.linkRefShortcut("ref")          // [ref]

// 自動連結
MarkdownInline.autolink("https://example.com") // <https://example.com>
MarkdownInline.emailAutolink("a@b.com")        // <a@b.com>

// 換行
MarkdownInline.hardBreak()                     // "  \n"
MarkdownInline.hardBreakBackslash()            // "\\\n"

// HTML 實體
MarkdownInline.htmlEntity("amp")               // &amp;
MarkdownInline.HTMLEntity.lt                   // &lt;
MarkdownInline.HTMLEntity.nbsp                 // &nbsp;

// 原始 HTML
MarkdownInline.rawHTML("<br>")                 // <br>

// 註腳引用
MarkdownInline.footnoteRef("1")                // [^1]
```

### Escaping → MarkdownEscaping

```swift
MarkdownEscaping.escape("*text*", context: .paragraph)   // \*text\*
MarkdownEscaping.escape("a|b", context: .tableCell)      // a\|b
MarkdownEscaping.escape("url with space", context: .url) // url%20with%20space
```

---

## 備註

### 關於 Soft line breaks

軟換行（Soft line breaks）在生成器中不需要特殊處理，因為：
- 輸入時直接使用 `\n` 即可
- Markdown 解析器會將單一換行視為軟換行

### 關於 Extended Autolinks

GFM 的 extended autolinks（自動偵測 `www.` 開頭的文字）是**解析器功能**，不是生成器功能。
生成器只需要輸出標準格式，解析器會自動處理。

---

## 測試覆蓋

目前共有 **69 個測試**，覆蓋所有已實作的功能。

```bash
cd markdown-swift && swift test
# 執行 69 tests, with 0 failures
```
