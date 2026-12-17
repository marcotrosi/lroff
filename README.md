# lroff

A simple Lua lib to create PDFs using `groff -ms`.

## Dependencies

- groff (1.23 or newer, uses `groff -Tpdf`)
- grap (for graphs)
- ghostscript (for EPS/PS images, they are converted to PDF with `ps2pdf`)

## Background

You may wonder why this lib even exists. The idea was to have a possibility to
generate PDF documents without installing _LaTeX_ or _Pandoc_ (for _Markdown_ to
PDF conversion) and just using what is probably already installed anyway. Also
I'm not sure if Markdown supports math and chemical formulas natively. So what
is the alternative? Most Unix-oid operating systems come with `roff` (`groff`,
`troff`, `pdfroff`, `nroff`) pre-installed, and can not only be used to display your
_manpages_, but can also be used to generated PDFs and HTML files. Still, why a
_Lua_ lib and why not writing _roff_ files directly? Ya sure, no problem -
technically - but it needs some practice and the _roff_ code is also not the
most intuitive. So _Lua_ can add some readability without creating custom _roff_
macros, and it takes away a bit of the pain when writing numbered lists and
tables - but not too much, you still have to know some _roff_. Also you can
generate multiple documents and using _Lua tables_ for tables and lists is also easier.


## Hello World Demo

Here is a little _hello world_ document.

```
l = require "lroff"

local d = l.new() -- create a new document

d:title "Hello World" -- set the document title

d:author "Name Family" -- add the authors name

d:institution "My Institution" -- add an institution

d:abstract("My abstract.", true) -- add abstract text, do not add ABSTRACT heading

d:heading1 "First Heading" -- add level 1 heading

d:paragraph [[sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed
diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata
sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod
tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores
et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet.]]

d:render() -- create PDF

os.exit(0)
```


## Functions Overview

- 🟢 supported
- 🟡 partially supported
- 🔴 not supported

| Support | Function                                           | Macro                      | Description                                                                                                   |
|---------|----------------------------------------------------|----------------------------|---------------------------------------------------------------------------------------------------------------|
| 🟢⚪️⚪️  | `new(cfg)`                                         |                            | Create a new document                                                                                         |
| 🟢⚪️⚪️  | `render()`                                         |                            | Render document, returns `true` (plus groff warnings) or `false` and an error message                         |
| 🟢⚪️⚪️  | `raw(s)`                                           | `any text`                 | Raw roff text, when a command you need is not yet implemented, to write actual groff-ms code                  |
| 🟢⚪️⚪️  | `text(s)`                                          | `any text`                 | For any text, in-text styling and macro insertion are applied                                                 |
| 🟢⚪️⚪️  | `report(s)`                                        | `.RP [no]`                 |                                                                                                               |
| ⚪️⚪️🔴  |                                                    | `.P1`                      |                                                                                                               |
| 🟢⚪️⚪️  | `date([s])`                                        | `.DA`                      | Print date                                                                                                    |
| 🟢⚪️⚪️  | `setdate([s])`                                     | `.ND`                      | Set date but do not print, use `\\*(DY` to insert it                                                          |
| 🟢⚪️⚪️  | `title(title_s)`                                   | `.TL`                      | Document title                                                                                                |
| 🟢⚪️⚪️  | `author(author_s)`                                 | `.AU`                      | Author name                                                                                                   |
| 🟢⚪️⚪️  | `institution(institution_s)`                       | `.AI`                      | Institution name                                                                                              |
| 🟢⚪️⚪️  | `abstract(abstract_s [, suppress_heading_b])`      | `.AB [no] / .AE`           | Abstract text, optionally do not add abstract header                                                          |
| 🟢⚪️⚪️  | `heading(heading_s, level_n),heading1-9(heading_s)`| `.NH`                      | Heading                                                                                                       |
| 🟢⚪️⚪️  | `subheading(subheading_s)                          | `.SH`                      | Subheading, like heading but without numbering                                                                |
| 🟢⚪️⚪️  | `paragraph(text_s)`                                | `.LP`                      | Paragraph text, without indentation                                                                           |
| 🟢⚪️⚪️  | `fparagraph(text_s)`                               | `.PP`                      | Paragraph text, first line indentation                                                                        |
| 🟢⚪️⚪️  | `hparagraph(text_s)`                               | `.XP`                      | Paragraph text, hanging indentation                                                                           |
| 🟢⚪️⚪️  | `quote(text_s)`                                    | `.QP`                      | Quote                                                                                                         |
| 🟢⚪️⚪️  | `qparagraph(text_s)`                               | `.QS / .QE`                | QuoteRegion???rename???                                                                                       |
| 🟢⚪️⚪️  | `list(lists_t, marker_s)`                          | `.RS / .RE, .IP`           | List, Marker by default bullets                                                                               |
| 🟢⚪️⚪️  | `blist(lists_t)`                                   | `.RS / .RE, .IP`           | Bullet list                                                                                                   |
| 🟢⚪️⚪️  | `hlist(lists_t)`                                   | `.RS / .RE, .IP`           | Hyphen list                                                                                                   |
| 🟢⚪️⚪️  | `nlist(lists_t)`                                   | `.RS / .RE, .IP`           | Numbered list                                                                                                 |
| 🟢⚪️⚪️  | `Nlist(lists_t)`                                   | `.RS / .RE, .IP`           | Numbered list                                                                                                 |
| 🟢⚪️⚪️  | `alist(lists_t)`                                   | `.RS / .RE, .IP`           | Alphabet list                                                                                                 |
| 🟢⚪️⚪️  | `Alist(lists_t)`                                   | `.RS / .RE, .IP`           | Alphabet list                                                                                                 |
| 🟢⚪️⚪️  | `rlist(lists_t)`                                   | `.RS / .RE, .IP`           | Roman list                                                                                                    |
| 🟢⚪️⚪️  | `Rlist(lists_t)`                                   | `.RS / .RE, .IP`           | Roman list                                                                                                    |
| 🟢⚪️⚪️  | `dlist(lists_t)`                                   | `.RS / .RE, .IP`           | Numbered list with parentheses                                                                                |
| 🟢⚪️⚪️  | `Dlist(lists_t)`                                   | `.RS / .RE, .IP`           | Numbered list with parentheses                                                                                |
| 🟢⚪️⚪️  | `code(text_s)`                                     | `.KS / .KE`                | Source Code                                                                                                   |
| 🟢⚪️⚪️  | `image(file_s, conf_t)`                            | `.PDFPIC`                  | Images, PDF files are embedded directly, EPS/PS files are converted to PDF first                              |
| 🟢⚪️⚪️  | `math(text_s, conf_t)`                             | `.EQ / .EN`                | Math                                                                                                          |
| 🟢⚪️⚪️  | `table(table_t, conf_t)`                           | `.TS / .TE`                | Tables                                                                                                        |
| 🟢⚪️⚪️  | `roman()`                                          | `.B`                       | Bold                                                                                                          |
| 🟢⚪️⚪️  | `bold()` or in-text as `!bo()`                     | `.B`                       | Bold                                                                                                          |
| 🟢⚪️⚪️  | `italic()` or in-text as `!it()`                   | `.I`                       | Italic                                                                                                        |
| 🟢⚪️⚪️  | `bolditalic()` or in-text as `!bi()`               | `.BI`                      | BoldItalic                                                                                                    |
| 🟢⚪️⚪️  | `mono()` or in-text as `!mo()`                     | `.CW`                      | Monofont                                                                                                      |
| 🟢⚪️⚪️  | `underline()` or in-text as `!ul()`                | `.UL`                      | Underline                                                                                                     |
| 🟢⚪️⚪️  | `boxed()` or in-text as `!bx()`                    | `.BX`                      | Boxed                                                                                                         |
| 🟢⚪️⚪️  | `larger(s, t)` or in-text as `!l1(), !l2(), !l3()` | `.LG`                      | Larger                                                                                                        |
| 🟢⚪️⚪️  | `smaller(s, t)` or in-text as `!s1(), !s2(), !s3()`| `.SM`                      | Smaller                                                                                                       |
| 🟢⚪️⚪️  | `super()` or in-text as `!sp()`                    | `\*[{] \*[}]`              | Superscript                                                                                                   |
| 🟢⚪️⚪️  | `sub()` or in-text as `!sb()`                      | `\*[<] \*[>]`              | Subscript                                                                                                     |
| 🟢⚪️⚪️  | `normal()`                                         | `.NL`                      | Normal                                                                                                        |
| 🟢⚪️⚪️  | `newpage(N)`                                       | `.bp [N]`                  | New Page                                                                                                      |
| 🟢⚪️⚪️  | `defcolor(n,d)`                                    | `.defcolor`                | Define Color. `lroff` comes with some predefined colors, see next chapter.                                    |
| 🟢⚪️⚪️  | `setcolor(n [, text_s])`                           | `.gcolor color`            | Set Stroke Color or set text color                                                                            |
| 🟢⚪️⚪️  | `#colorname(text_s)`                               | `\m[color] / \m[]`         | Set Text Color                                                                                                |
| 🟢⚪️⚪️  | `nocolor()` or `setcolor()`                        | `.gcolor`                  | Set Stroke Color to default                                                                                   |
| 🟢⚪️⚪️  | `setfillcolor(n)`                                  | `.fcolor color`            | Set Fill Color                                                                                                |
| 🟢⚪️⚪️  | `nofillcolor()` or `setfillcolor()`                | `.fcolor`                  | Set Fill Color to default                                                                                     |


## Predefined Colors


## Groff Resources

- groff
    - [man7 groff(1) manpage](https://man7.org/linux/man-pages/man1/groff.1.html)
    - [man7 groff(7) manpage](https://man7.org/linux/man-pages/man7/groff.7.html)
- groff-ms
    - [gnu groff-ms manual](https://www.gnu.org/software/groff/manual/html_node/ms.html)
    - [groff-ms cheatsheet](https://l04db4l4nc3r.github.io/groff-cheatsheet/)
    - [man7 groff-ms manpage](https://man7.org/linux/man-pages/man7/groff_ms.7.html)
    - [linux.die groff-ms manpage](https://linux.die.net/man/7/groff_ms)
- eqn
    - [groff-eqn](https://douglasrumbaugh.com/post/groff-eqn/)


## ToDo

- add rule checks, means remember which commands have been set so far and report if mandatory commands are missing
- same and next,prev level heading functions ???
- learn about .DS FAM
- learn about pre and post and escaping
- learn about .NS S
- implement .SH
- Color can also be disabled with the -c command-line option.
- automatic detection of tbl eqn images drawings graphs chemicals ..., manually turn on in config in case of text() was used
- custom user cli call
- option to generate roff file instead of PDF
