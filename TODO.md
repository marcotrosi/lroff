# lroff ToDo

## Cleanup

- `list()` / `list_helper()` have a `level` variable that is counted up but not used, idea: different markers per level for `blist()`, e.g. `•` `–` `○`

## Features

- option to generate roff file instead of PDF (the `keep` option already keeps the roff file, but still runs groff)
- automatic detection of tbl eqn images drawings graphs chemicals ..., manually turn on in config in case of text() was used; in `render()` groff is always called with `-e -t -p -G`
- custom user cli call
- add rule checks, means remember which commands have been set so far and report if mandatory commands are missing, e.g. `report()` must come before `title()` and before any text
- same and next,prev level heading functions ???
- `image()`: automatic conversion of other image formats (PNG, JPG, ...), e.g. with ImageMagick
- `math()`: also test eqn2graph and insert the result as image
- `.P1` is not supported yet
- `$(YR)` and `$(DW)` always use today's date, also when another document date is set with `setdate()`
- rename `qparagraph()` ???

## To Check

- `image()`: can the height be given without width (separated by spaces), like it works with math?
- demo: "fix newline issue" in the colored words paragraph (`#pink(!bo(RED)) !bo(#120(GREEN)) #blue(BLUE)`), probably fixed since the in-text styles no longer create new lines

## Learn

- learn about .DS FAM (font family, e.g. `.ds FAM C` for Courier, `.ds FAM T` for Times), see manual
- learn about pre and post
- learn about .NS S
- Color can also be disabled with the -c command-line option.
