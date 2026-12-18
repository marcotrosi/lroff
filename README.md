<img width="2000" height="405" alt="lroff_header" src="https://github.com/user-attachments/assets/2d0cb348-bf09-4777-b7a4-2133cb5235e4" />


# lroff

A simple Lua lib to create PDFs using `groff -ms`.

## Dependencies

- groff (1.23 or newer, uses `groff -Tpdf`)
- grap (only for graphs, it is not part of groff)
- ghostscript (for EPS/PS images, they are converted to PDF with `ps2pdf`)
- ImageMagick or GraphicsMagick (for PNG, JPG, GIF, TIFF, BMP and WebP images, they are converted to PDF; on macOS the built-in `sips` is used when neither is installed)
- poppler's `pdfinfo` or ImageMagick's `identify` (for all images, groff's `.PDFPIC` reads the image size with it)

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

local ok, msg = d:render() -- create PDF

if msg and msg ~= "" then io.stderr:write(msg) end -- errors or groff warnings

os.exit(ok and 0 or 1)
```

A bigger example showing all features is `demo/demo.lua`; its result is
`demo/demo.pdf`. The tests are in `demo/test.lua`: first it runs automatic
checks and prints the results, e.g. that the text of every function reaches
the page as typed, the rule-check warnings, the groff options and the error
messages; then it writes `demo/test.pdf`, where every test says what you
should see. Its exit code is 1 if a check fails. Run both scripts inside the
`demo` folder, they use the images there; `test.lua` always tests the
`lroff.lua` of the repository.


## Configuration

`new(cfg)` takes an optional table with these fields.

| Field     | Default        | Description                                                                    |
|-----------|----------------|--------------------------------------------------------------------------------|
| `output`  | `"output.pdf"` or `"output.roff"` | Name of the file to create, the default depends on `format` |
| `toc`     | `false`        | `true` adds a table of contents at the end, and headings get entries in it     |
| `tmpfile` | unique name    | Base name of the temporary files (roff file, converted images, groff output). By default a new unique name per document, from `os.tmpname()` |
| `keep`    | `false`        | `true` keeps the temporary files after `render()`, e.g. to look at the generated roff file |
| `format`  | `"pdf"`        | `"pdf"` creates a PDF, `"roff"` only writes the roff file, see [Roff Output](#roff-output) |
| `paper`   | groff's default, US letter | Paper size, e.g. `"a4"`, `"a5"`, `"letter"`, `"legal"`; an `l` at the end means landscape, e.g. `"a4l"` |
| `groff`   | `"groff"`      | The groff program, e.g. a full path like `"/opt/groff/bin/groff"` |
| `groffoptions` | none      | Extra groff options, added to the ones `lroff` uses, see [groff Options](#groff-options) |
| `header`  | page number in the center | Text at the top of every page, a table with the fields `left`, `center` and `right`, see [Header and Footer](#header-and-footer) |
| `footer`  | none           | Text at the bottom of every page, a table like `header` |
| `firstpageheader` | `false` | `true` prints the header also on page 1 (groff's `.P1`) |


### Roff Output

With `format = "roff"` `render()` writes the generated roff file instead of a
PDF, e.g. to look at it, edit it, or process it yourself. Converted EPS/PS
images are stored next to it as `<name>.img1.pdf`, `<name>.img2.pdf`, ...,
because the roff file refers to them. The first line of the roff file is a
comment with the command that creates the PDF, e.g.

```
.\" created by lroff, create the PDF with: groff -Tpdf -ms -t 'output.roff' > 'output.pdf'
```

The command contains only the groff options the document needs, see
[groff Options](#groff-options).


### Header and Footer

Every page has a header and a footer with a left, a center and a right part.
By default the header shows the page number in the center, except on page 1,
and the footer is empty. The parts can be set when creating the document:

```lua
local d = l.new{
   header = { left = "$(TN)", right = "$(DY)" },  -- the center keeps the page number
   footer = { center = "Page $(PN)" },
   firstpageheader = true,                        -- the header also on page 1
}
```

A part that is not given keeps its default, `""` removes it, e.g.
`header = { center = "" }` removes the page number. The parts can contain
in-text styles and `$(...)` strings, `$(PN)` is the number of each page. A
cover page from `report()` has no header and footer.

These are configuration options and not functions, because groff's `.P1`
only works before any text; `lroff` puts all of them at the start of the
document.


### groff Options

`render()` calls groff only with the options the document needs:

| Option | Used when the document contains                    | Preprocessor     |
|--------|----------------------------------------------------|------------------|
| `-e`   | `math()`, or `.EQ` in `raw()`                      | eqn, math        |
| `-t`   | `table()`, or `.TS` in `raw()`                     | tbl, tables      |
| `-p`   | `.PS` in `raw()`                                   | pic, drawings    |
| `-G`   | `.G1` in `raw()`                                   | grap, graphs     |
| `-j`   | `.cstart` in `raw()`                               | chem, chemistry  |
| `-U`   | `image()`                                          | unsafe mode, needed by `.PDFPIC` |

So `grap` only has to be installed when a document contains graphs.

The config option `paper` adds `-dpaper=<size> -P-p<size>`, and
`groffoptions` adds any other options, e.g. macro packages (`-m`), strings
(`-d`) or registers (`-r`). It can be given in two ways:

```lua
-- a table: every entry is one option, it is quoted for the shell, so values
-- with spaces or special characters are safe
local d = l.new{ groffoptions = { "-rPS=11", "-dmytext=Hello World" } }

-- a string: passed to the shell as it is
local d = l.new{ groffoptions = "-rPS=11 -mpdfmark" }
```

The full command is: `<groff> -Tpdf [-U] -ms <detected options> <paper> <groffoptions> <file>`.


### Rule Checks

Some functions must be called in a certain order. `lroff` checks it and
reports mistakes as warnings with the file and line of the call, e.g.

```
lroff warning: mydoc.lua:12: author() needs title() before it
```

The warnings are returned by `render()` together with groff's messages, the
PDF is still created. The rules are:

- `report()` must be called first, before `title()`, `author()`, `institution()`, `abstract()` and any text, and it needs a `title()`
- `title()` can only be called once
- `author()` needs `title()` before it
- `institution()` needs `author()` before it
- `abstract()` needs `title()` before it and can only be called once
- `title()`, `author()`, `institution()` and `abstract()` must be called before any text

"Any text" means every function that puts something on the page, e.g.
headings, paragraphs, lists, tables, images, code and the font functions.
`raw()` does not count, because `lroff` does not know what it contains, and
neither do `date()`, `setdate()`, `defcolor()` and `setcolor()` without text.


## Text

All text given to `lroff` functions is printed as it is: double quotes,
backslashes, and lines starting with `.` or `'` are escaped automatically.
The only exception is `raw()`, which passes its text unchanged to groff, so you
can use any _roff_ code there.

Text given to `paragraph()`, `fparagraph()`, `hparagraph()`, `quote()`,
`qparagraph()`, `abstract()`, `text()`, list items, table cells and the text of
`setcolor()` / `setfillcolor()` may additionally contain in-text styles.

| In-text style         | Result                                                              |
|-----------------------|---------------------------------------------------------------------|
| `!bo(text)`           | bold                                                                |
| `!it(text)`           | italic                                                              |
| `!bi(text)`           | bold italic                                                         |
| `!mo(text)`           | mono font                                                           |
| `!ul(text)`           | underlined                                                          |
| `!bx(text)`           | boxed                                                               |
| `!sp(text)`           | superscript, e.g. `x!sp(2)`                                         |
| `!sb(text)`           | subscript, e.g. `H!sb(2)O`                                          |
| `!l1()` `!l2()` `!l3()` | 1, 2 or 3 steps larger                                            |
| `!s1()` `!s2()` `!s3()` | 1, 2 or 3 steps smaller                                           |
| `#colorname(text)`    | colored text, e.g. `#red(warning)`; any predefined or defined color |
| `$(DY)`               | the document date, see `date()` and `setdate()`                     |
| `$(MO)`               | the current month name                                              |
| `$(YR)`               | the current year                                                    |
| `$(DW)`               | the current day of the week                                         |
| `$(TN)`               | the title, see `title()`                                            |
| `$(AN)`               | the authors, separated by commas, see `author()`                    |
| `$(PN)`               | the page number, e.g. for `header` and `footer`                     |

Styles can be combined and nested, e.g. `#red(!bo(text))`,
`!bo(#red(text))` or `!bo(bold !it(italic) bold)`. Unknown styles like
`!xx(text)` and any other `$(...)`, like `$(5)`, are printed as typed.


## Functions Overview

- 🟢 supported
- 🟡 partially supported
- 🔴 not supported

Arguments in `[ ]` are optional. The suffix of an argument name tells its type: `_s` string, `_n` number, `_b` boolean, `_t` table.

| Support | Function                                           | Macro                      | Description                                                                                                   |
|---------|----------------------------------------------------|----------------------------|---------------------------------------------------------------------------------------------------------------|
| 🟢      | `new([cfg_t])`                                     |                            | Create a new document, see [Configuration](#configuration)                                                    |
| 🟢      | `render()`                                         |                            | Create the PDF. Returns `true` and possible warnings (from `lroff`'s [rule checks](#rule-checks) and from groff), or `false` and an error message. On error an existing output file is not changed. Temporary files are removed afterwards, see `keep` |
| 🟢      | `raw(roff_s)`                                      | any roff code              | Raw roff code, not escaped, for anything `lroff` does not support yet                                         |
| 🟢      | `text(text_s)`                                     |                            | Text on a new line, without starting a new paragraph                                                          |
| 🟢      | `report([no_repeat_b])`                            | `.RP [no]`                 | Report style: title, author, institution, abstract and date go on a separate cover page. They are repeated at the top of page 1, unless `no_repeat_b` is `true`. Must be called before `title()` |
| 🟢      | `date([date_s])`                                   | `.DA`                      | Print the date at the bottom of the pages, by default today's date                                            |
| 🟢      | `setdate([date_s])`                                | `.ND`                      | Set the document date without printing it, insert it in text with `$(DY)`                                     |
| 🟢      | `title(title_s)`                                   | `.TL`                      | Document title                                                                                                |
| 🟢      | `author(author_s)`                                 | `.AU`                      | Author name                                                                                                   |
| 🟢      | `institution(institution_s)`                       | `.AI`                      | Institution name                                                                                              |
| 🟢      | `abstract(abstract_s [, no_heading_b])`            | `.AB [no] / .AE`           | Abstract text, `no_heading_b` = `true` leaves out the ABSTRACT heading                                         |
| 🟢      | `heading(heading_s, level_n)`, `heading1(heading_s)` to `heading9(heading_s)` | `.NH`, `.XN` | Numbered heading. With `toc` enabled it gets an entry in the table of contents                   |
| 🟢      | `subheading(subheading_s)`                         | `.SH`                      | Heading without number                                                                                        |
| 🟢      | `toc([reset_b])`                                   | `.PX`, `.TC`               | Print the table of contents here. `reset_b` = `true` starts a new page with roman page numbers. Not needed with the `toc` option |
| 🟢      | `paragraph(text_s)`                                | `.LP`                      | Paragraph without indentation                                                                                 |
| 🟢      | `fparagraph(text_s)`                               | `.PP`                      | Paragraph with first line indentation                                                                         |
| 🟢      | `hparagraph(text_s)`                               | `.XP`                      | Paragraph with hanging indentation                                                                            |
| 🟢      | `quote(text_s)`                                    | `.QP`                      | Quote, a paragraph indented left and right                                                                    |
| 🟢      | `qparagraph(text_s)`                               | `.QS / .QE`                | Quote block, indented left and right                                                                          |
| 🟢      | `list(list_t [, marker_s])`                        | `.RS / .RE, .IP`           | List with the given marker (roff code, e.g. `"\\[sq]"`), by default bullets. A table inside the list table makes a sub list |
| 🟢      | `blist(list_t)`                                    | `.RS / .RE, .IP`           | Bullet list `•`                                                                                               |
| 🟢      | `hlist(list_t)`                                    | `.RS / .RE, .IP`           | Hyphen list `-`                                                                                               |
| 🟢      | `nlist(list_t)`                                    | `.RS / .RE, .IP`           | Numbered list `1.`, sub lists start again at `1.`                                                             |
| 🟢      | `Nlist(list_t)`                                    | `.RS / .RE, .IP`           | Multi-level numbered list `1.`, `1.1.`, `1.1.1.`                                                              |
| 🟢      | `alist(list_t)`                                    | `.RS / .RE, .IP`           | Alphabet list `a)`                                                                                            |
| 🟢      | `Alist(list_t)`                                    | `.RS / .RE, .IP`           | Alphabet list `A)`                                                                                            |
| 🟢      | `rlist(list_t)`                                    | `.RS / .RE, .IP`           | Roman number list `i)`                                                                                        |
| 🟢      | `Rlist(list_t)`                                    | `.RS / .RE, .IP`           | Roman number list `I)`                                                                                        |
| 🟢      | `dlist(list_t)`                                    | `.RS / .RE, .IP`           | Number list `1)`                                                                                              |
| 🟢      | `Dlist(list_t)`                                    | `.RS / .RE, .IP`           | Number list with leading zeros, so all numbers have the same width, e.g. `01)` to `10)` in a list with 10 items |
| 🟢      | `code(code_s)`                                     | `.KS / .KE`, `.B1 / .B2`   | Source code in a box, every line kept as it is                                                                |
| 🟢      | `image(file_s [, cfg_t])`                          | `.PDFPIC`                  | Image. PDF files are embedded directly, EPS/PS and PNG/JPG/GIF/TIFF/BMP/WebP files are converted to PDF first (see dependencies). `cfg_t` fields: `align` (`"left"`, `"center"`, `"right"` or an indentation like `"3c"`), `width`, `height`. The proportions are always kept: with only `width` or only `height` the other one follows, with both the image gets as large as possible within both. Without size the image gets its natural width, at most the line width. Image paths must not contain spaces, a limitation of groff's `.PDFPIC` (converted images are not affected). A missing or unconvertible image is reported by `render()` |
| 🟢      | `math(eqn_s [, cfg_t])`                            | `.EQ / .EN`                | Math formula in _eqn_ syntax. `cfg_t` fields: `align` (`"left"`, `"center"`, `"right"` or an indentation), `label` |
| 🟢      | `table(table_t [, cfg_t])`                         | `.TS / .TE`                | Table from a table of rows. `cfg_t` fields: `options` (_tbl_ options as string or table, default `allbox`), `format` (table of _tbl_ format lines). With the default options and format the table spans the full width, the first row is bold and centered, the other rows are roman and left aligned |
| 🟢      | `roman(text_s [, post_s [, pre_s]])`               | `.R`                       | Roman (normal) font                                                                                           |
| 🟢      | `bold(text_s [, post_s [, pre_s]])`                | `.B`                       | Bold. `post_s` is appended and `pre_s` prepended in the previous font, without space                          |
| 🟢      | `italic(text_s [, post_s [, pre_s]])`              | `.I`                       | Italic                                                                                                        |
| 🟢      | `bolditalic(text_s [, post_s [, pre_s]])`          | `.BI`                      | Bold italic                                                                                                   |
| 🟢      | `mono(text_s [, post_s [, pre_s]])`                | `.CW`                      | Mono font                                                                                                     |
| 🟢      | `underline(text_s [, post_s])`                     | `.UL`                      | Underline                                                                                                     |
| 🟢      | `boxed(text_s)`                                    | `.BX`                      | Boxed                                                                                                         |
| 🟢      | `larger([text_s [, steps_n]])`                     | `.LG`                      | Larger by `steps_n` steps (default 1). Without text, all following text is larger until `normal()`            |
| 🟢      | `smaller([text_s [, steps_n]])`                    | `.SM`                      | Smaller, like `larger()`                                                                                      |
| 🟢      | `normal()`                                         | `.NL`                      | Back to normal size                                                                                           |
| 🟢      | `super(text_s)`                                    | `\*{ \*}`                  | Superscript                                                                                                   |
| 🟢      | `sub(text_s)`                                      | `\*< \*>`                  | Subscript                                                                                                     |
| 🟢      | `newpage([page_n])`                                | `.bp [N]`                  | New page, optionally with the given page number                                                               |
| 🟢      | `defcolor(name_s, value)`                          | `.defcolor`                | Define a color, `value` as `"#RRGGBB"` or `{r, g, b}` with values from 0 to 1. See [Predefined Colors](#predefined-colors) |
| 🟢      | `setcolor(name_s [, text_s])`                      | `.gcolor color`            | Set the text and line color. With `text_s` only this text gets the color, afterwards the previous color is restored |
| 🟢      | `nocolor()` or `setcolor()`                        | `.gcolor default`          | Set the text and line color back to default                                                                   |
| 🟢      | `setfillcolor(name_s [, text_s])`                  | `.fcolor color`            | Set the fill color of filled drawings. With `text_s` the previous fill color is restored after this text      |
| 🟢      | `nofillcolor()` or `setfillcolor()`                | `.fcolor default`          | Set the fill color back to default                                                                            |


## Predefined Colors

These colors can be used right away, e.g. `#ocean(text)` or `setcolor "ocean"`.

| Name | Value | Name | Value | Name | Value |
|------|-------|------|-------|------|-------|
| `navy` | `#0945BC` | `ocean` | `#105CFB` | `steel` | `#A7C5FD` |
| `petrol` | `#1380BC` | `azure` | `#1DADFC` | `sky` | `#A7E2FD` |
| `sea` | `#1FBFBD` | `aqua` | `#29ECFD` | `baby` | `#A9F7FE` |
| `emerald` | `#1DBF83` | `turquoise` | `#2CFED3` | `tiffany` | `#A9FEF0` |
| `gras` | `#1CBD48` | `slime` | `#29FD3E` | `mint` | `#A8FEB6` |
| `pear` | `#91BD24` | `lime` | `#C0FD33` | `apple` | `#E9FEAA` |
| `olive` | `#BEB626` | `lemon` | `#FFF636` | `butter` | `#FFFBAA` |
| `mustard` | `#BD8F1F` | `honey` | `#FED230` | `oat` | `#FEE8A9` |
| `rust` | `#BE4F16` | `pumpkin` | `#FC6921` | `peach` | `#FECAA8` |
| `royal` | `#BC0711` | `cherry` | `#FC0D1B` | `rose` | `#FDA6A7` |
| `bordeaux` | `#BD0D60` | `pink` | `#FC1681` | `petals` | `#FDA8D2` |
| `purple` | `#BC1BBC` | `fuchsia` | `#FB28FC` | `orchid` | `#FDA9FD` |
| `obsidian` | `#7E1ABD` | `violet` | `#AA26FB` | `lavender` | `#E0A9FD` |
| `black` | `#000000` | `grey1` | `#191919` | `grey2` | `#343434` |
| `grey3` | `#4E4E4E` | `grey4` | `#676767` | `grey5` | `#808080` |
| `grey6` | `#9A9A9A` | `grey7` | `#B3B3B3` | `grey8` | `#CCCCCC` |
| `grey9` | `#E6E6E6` | `white` | `#FFFFFF` | `red` | `#FF0000` |
| `green` | `#00FF00` | `blue` | `#0000FF` | `darkred` | `#7F0000` |
| `darkgreen` | `#007F00` | `darkblue` | `#00007F` | `yellow` | `#FFFF00` |
| `cyan` | `#00FFFF` | `magenta` | `#FF00FF` | `lightyellow` | `#FFFF7F` |
| `lightcyan` | `#7FFFFF` | `lightmagenta` | `#FF7FFF` | `210` | `#FF7F00` |
| `120` | `#7FFF00` | `012` | `#007FFF` | `201` | `#FF007F` |
| `021` | `#00FF7F` | `102` | `#7F00FF` | `211` | `#FF7F7F` |
| `121` | `#7FFF7F` | `112` | `#7F7FFF` | `101` | `#7F007F` |
| `110` | `#7F7F00` | `011` | `#007F7F` | `grey` | `#7F7F7F` |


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

See [TODO.md](TODO.md).
