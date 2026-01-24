# lroff

A simple Lua lib to create PDFs using `groff -ms`.

## Dependencies

- groff
- grap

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


## Demo

Here is a little demo document to showcase some of the features.


## Supported Macros Overview

- 🟢 supported
- 🟡 partially supported
- 🔴 not supported

| Macro                      | Support | Function                                           | Description                                                                                               |
|----------------------------|---------|----------------------------------------------------|-----------------------------------------------------------------------------------------------------------|
| `any text`                 | 🟢⚪️⚪️  | `text(s)`                                          | Can be used for any text, or when a command you need is not yet implemented to write actual groff-ms code.|
| `.RP [no]`                 | ⚪️⚪️🔴  |                                                    |                                                                                                           |
| `.P1`                      | ⚪️⚪️🔴  |                                                    |                                                                                                           |
| `.DA [xxx]`                | ⚪️⚪️🔴  |                                                    |                                                                                                           |
| `.ND [xxx]`                | ⚪️⚪️🔴  |                                                    |                                                                                                           |
| `.TL`                      | 🟢⚪️⚪️  | `title(title_s)`                                   | Document title                                                                                            |
| `.AU`                      | 🟢⚪️⚪️  | `author(author_s)`                                 | Author name                                                                                               |
| `.AI`                      | 🟢⚪️⚪️  | `institution(institution_s)`                       | Institution name                                                                                          |
| `.AB [no] / .AE`           | 🟢⚪️⚪️  | `abstract(abstract_s [, suppress_heading_b])`      | Abstract text, optionally do not add abstract header                                                      |
| `.NH`                      | 🟢⚪️⚪️  | `heading(heading_s, level_n),heading1-9(heading_s)`| Heading                                                                                                   |
| `.SH`                      | ⚪️⚪️🔴  |                                                    |                                                                                                           |
| `.LP`                      | 🟢⚪️⚪️  | `paragraph(text_s)`                                | Paragraph text, without indentation                                                                       |
| `.PP`                      | 🟢⚪️⚪️  | `fparagraph(text_s)`                               | Paragraph text, first line indentation                                                                    |
| `.XP`                      | 🟢⚪️⚪️  | `hparagraph(text_s)`                               | Paragraph text, hanging indentation                                                                       |
| `.QP`                      | 🟢⚪️⚪️  | `quote(text_s)`                                    | Quote                                                                                                     |
| `.QS / .QE`                | 🟢⚪️⚪️  | `qparagraph(text_s)`                               | QuoteRegion???rename???                                                                                   |
| `.RS / .RE, .IP`           | 🟢⚪️⚪️  | `list(lists_t, marker_s)`                          | List, Marker by default bullets                                                                           |
| `.RS / .RE, .IP`           | 🟢⚪️⚪️  | `blist(lists_t)`                                   | Bullet list                                                                                               |
| `.RS / .RE, .IP`           | 🟢⚪️⚪️  | `hlist(lists_t)`                                   | Hyphen list                                                                                               |
| `.RS / .RE, .IP`           | 🟢⚪️⚪️  | `nlist(lists_t)`                                   | Numbered list                                                                                             |
| `.RS / .RE, .IP`           | 🟢⚪️⚪️  | `Nlist(lists_t)`                                   | Numbered list                                                                                             |
| `.RS / .RE, .IP`           | 🟢⚪️⚪️  | `alist(lists_t)`                                   | Alphabet list                                                                                             |
| `.RS / .RE, .IP`           | 🟢⚪️⚪️  | `Alist(lists_t)`                                   | Alphabet list                                                                                             |
| `.RS / .RE, .IP`           | 🟢⚪️⚪️  | `rlist(lists_t)`                                   | Roman list                                                                                                |
| `.RS / .RE, .IP`           | 🟢⚪️⚪️  | `Rlist(lists_t)`                                   | Roman list                                                                                                |
| `.RS / .RE, .IP`           | 🟢⚪️⚪️  | `dlist(lists_t)`                                   | Numbered list with parentheses                                                                            |
| `.RS / .RE, .IP`           | 🟢⚪️⚪️  | `Dlist(lists_t)`                                   | Numbered list with parentheses                                                                            |
| `.KS / .KE`                | 🟢⚪️⚪️  | `code(text_s)`                                     | Source Code                                                                                               |
| `.PSPIC`                   | 🟢⚪️⚪️  | `image(file_s, conf_t)`                            | Images                                                                                                    |
| `.EQ / .EN`                | 🟢⚪️⚪️  | `math(text_s, conf_t)`                             | Math                                                                                                      |
| `.TS / .TE`                | 🟢⚪️⚪️  | `table(table_t, conf_t)`                           | Tables                                                                                                    |
| `.B`                       | 🟢⚪️⚪️  | `bold() or in-text as !bo()`                       | Bold                                                                                                      |
| `.I`                       | 🟢⚪️⚪️  | `italic() or in-text as !it()`                     | Italic                                                                                                    |
| `.BI`                      | 🟢⚪️⚪️  | `bolditalic() or in-text as !bi()`                 | BoldItalic                                                                                                |
| `.CW`                      | 🟢⚪️⚪️  | `mono() or in-text as !mo()`                       | Monofont                                                                                                  |
| `.UL`                      | 🟢⚪️⚪️  | `underline() or in-text as !ul()`                  | Underline                                                                                                 |
| `.BX`                      | 🟢⚪️⚪️  | `boxed() or in-text as !bx()`                      | Boxed                                                                                                     |
| `.LG`                      | 🟢⚪️⚪️  | `larger() or in-text as !lx()`                     | Larger                                                                                                    |
| `.SM`                      | 🟢⚪️⚪️  | `smaller() or in-text as !sx()`                    | Smaller                                                                                                   |
| `.NL`                      | 🟢⚪️⚪️  | `normal()`                                         | Normal                                                                                                    |
| `\*[{] \*[}]`              | 🟢⚪️⚪️  | `super() or in-text as !sp()`                      | Superscript                                                                                               |
| `\*[<] \*[>]`              | 🟢⚪️⚪️  | `sub() or in-text as !sb()`                        | Subscript                                                                                                 |
| `.bp [N]`                  | 🟢⚪️⚪️  | `newpage(N)`                                       | New Page                                                                                                  |
| `.defcolor`                | 🟢⚪️⚪️  | `defcolor(n,d)`                                    | Define Color                                                                                              |
| `.gcolor color`            | 🟢⚪️⚪️  | `setcolor(n [, text_s])`                           | Set Stroke Color or set text color                                                                        |
| `\m[color] / \m[]`         | 🟢⚪️⚪️  | `#colorname(text_s)`                               | Set Text Color                                                                                            |
| `.gcolor`                  | 🟢⚪️⚪️  | `nocolor()` or `setcolor()`                        | Set Stroke Color to default                                                                               |
| `.fcolor color`            | 🟢⚪️⚪️  | `setfillcolor(n)`                                  | Set Fill Color                                                                                            |
| `.fcolor`                  | 🟢⚪️⚪️  | `nofillcolor(n)` or `setfillcolor()`               | Set Fill Color to default                                                                                 |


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
