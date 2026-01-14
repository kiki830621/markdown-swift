# References

## Specifications

This library follows two specifications:

### CommonMark (Base Specification)

- **Online**: <https://spec.commonmark.org/0.31.2/>
- **Local**: [commonmark-spec-0.31.2.txt](./commonmark-spec-0.31.2.txt)

CommonMark is the standard, unambiguous syntax specification for Markdown.
It defines the core syntax that all Markdown implementations should support.

### GitHub Flavored Markdown (GFM)

- **Online**: <https://github.github.com/gfm/>
- **Local**: [gfm-spec.txt](./gfm-spec.txt)

GFM is a **superset of CommonMark** that adds extensions:

- Tables
- Strikethrough
- Autolinks
- Task lists

---

## Key Sections (CommonMark)

- [4.1 Thematic breaks](https://spec.commonmark.org/0.31.2/#thematic-breaks)
- [4.2 ATX headings](https://spec.commonmark.org/0.31.2/#atx-headings)
- [4.4 Indented code blocks](https://spec.commonmark.org/0.31.2/#indented-code-blocks)
- [4.5 Fenced code blocks](https://spec.commonmark.org/0.31.2/#fenced-code-blocks)
- [4.8 Paragraphs](https://spec.commonmark.org/0.31.2/#paragraphs)
- [5.1 Block quotes](https://spec.commonmark.org/0.31.2/#block-quotes)
- [5.3 Lists](https://spec.commonmark.org/0.31.2/#lists)
- [6.1 Backslash escapes](https://spec.commonmark.org/0.31.2/#backslash-escapes)
- [6.4 Emphasis](https://spec.commonmark.org/0.31.2/#emphasis-and-strong-emphasis)
- [6.5 Links](https://spec.commonmark.org/0.31.2/#links)
- [6.6 Images](https://spec.commonmark.org/0.31.2/#images)
- [6.3 Code spans](https://spec.commonmark.org/0.31.2/#code-spans)

## Key Sections (GFM)

### Block Elements
- [4.1 Thematic breaks](https://github.github.com/gfm/#thematic-breaks)
- [4.2 ATX headings](https://github.github.com/gfm/#atx-headings)
- [4.4 Indented code blocks](https://github.github.com/gfm/#indented-code-blocks)
- [4.5 Fenced code blocks](https://github.github.com/gfm/#fenced-code-blocks)
- [4.6 HTML blocks](https://github.github.com/gfm/#html-blocks)
- [4.8 Paragraphs](https://github.github.com/gfm/#paragraphs)
- [5.1 Block quotes](https://github.github.com/gfm/#block-quotes)
- [5.2 List items](https://github.github.com/gfm/#list-items)
- [5.3 Lists](https://github.github.com/gfm/#lists)

### Inline Elements
- [6.1 Backslash escapes](https://github.github.com/gfm/#backslash-escapes)
- [6.4 Emphasis and strong emphasis](https://github.github.com/gfm/#emphasis-and-strong-emphasis)
- [6.5 Strikethrough](https://github.github.com/gfm/#strikethrough-extension-)
- [6.6 Links](https://github.github.com/gfm/#links)
- [6.7 Images](https://github.github.com/gfm/#images)
- [6.10 Code spans](https://github.github.com/gfm/#code-spans)

### GFM Extensions
- [4.10 Tables](https://github.github.com/gfm/#tables-extension-)
- [6.5 Strikethrough](https://github.github.com/gfm/#strikethrough-extension-)
- [6.11 Autolinks](https://github.github.com/gfm/#autolinks-extension-)

## Characters to Escape

From [6.1 Backslash escapes](https://github.github.com/gfm/#backslash-escapes):

```
ASCII punctuation characters that can be escaped:
! " # $ % & ' ( ) * + , - . / : ; < = > ? @ [ \ ] ^ _ ` { | } ~
```

## Implementation Notes

### Paragraph Escaping
In paragraph context, we escape:
- `\` - backslash (escape character itself)
- `*` - emphasis marker
- `_` - emphasis marker
- `` ` `` - code span marker
- `[` `]` - link text markers
- `#` - heading marker (at line start)
- `<` `>` - HTML/autolink markers

### Table Cell Escaping
In addition to paragraph escaping:
- `|` - cell separator

### Code Span Handling
According to GFM spec (6.10):
- Use n+1 backticks to wrap text containing n consecutive backticks
- Add space padding if text starts or ends with backtick
