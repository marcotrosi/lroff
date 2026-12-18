-- lroff tests, run in this folder: lua test.lua
--
-- Part 1, automatic checks: everything a PDF can not show, e.g. warnings,
-- error messages, the groff command and temporary files, and whether the text
-- of every function reaches the page as typed (checked with groff's plain
-- text output). The results are printed, the exit code is 1 if a check fails.
--
-- Part 2, visual checks: written to test.pdf, every test says what you should
-- see. If the output differs, something is broken.

package.path = "../?.lua;" .. package.path -- test the lroff.lua of this repository

local l = require "lroff"

-- PART 1: AUTOMATIC CHECKS

-- helpers <<<

local Base    = os.tmpname() -- the temporary files of the checks are named Base_n...
local Created = { Base }     -- removed at the end of part 1
local Count   = 0

local function tmp(suffix) -- name for a new temporary file
   Count = Count + 1
   local f = Base .. "_" .. Count .. (suffix or "")
   table.insert(Created, f)
   return f
end

local function remember(f) -- a file created by lroff, removed at the end
   table.insert(Created, f)
   return f
end

local function readfile(f)
   local h = io.open(f, "rb")
   if not h then return nil end
   local s = h:read("*a")
   h:close()
   return s
end

local function writefile(f, s)
   local h = assert(io.open(f, "wb"))
   h:write(s)
   h:close()
end

local function exists(f)
   return readfile(f) ~= nil
end

local function run(cmd) -- output of a shell command, stdout and stderr
   local p = io.popen(cmd .. " 2>&1")
   local s = p:read("*a")
   p:close()
   return s
end

local function contains(s, part)
   return s ~= nil and s:find(part, 1, true) ~= nil
end

local function occurrences(s, part)
   local n, pos = 0, 1
   while true do
      local i = s:find(part, pos, true)
      if not i then return n end
      n, pos = n + 1, i + 1
   end
end

local Passed, Failed = 0, 0

local function check(name, ok, detail)
   if ok then
      Passed = Passed + 1
      print("ok    " .. name)
   else
      Failed = Failed + 1
      print("FAIL  " .. name)
      if detail then print((("      " .. tostring(detail)):gsub("\n", "\n      "))) end
   end
end

local function section(name)
   print("\n== " .. name)
end

-- builds a document with format "roff", returns the roff text, the results
-- of render() and the file name
local function roff(build, cfg)
   cfg = cfg or {}
   cfg.format = "roff"
   cfg.output = cfg.output or tmp(".roff")
   local d = l.new(cfg)
   build(d)
   local ok, msg = d:render()
   -- converted images are kept next to the roff file, see image() in lroff.lua
   local Base = cfg.output:gsub("%.roff$", ""):gsub("%s", "_")
   for i = 1, #d.Images do remember(Base .. ".img" .. i .. ".pdf") end
   return readfile(cfg.output) or "", ok, msg, cfg.output
end

-- builds a document with format "pdf", returns the results of render() and the file name
local function pdf(build, cfg)
   cfg = cfg or {}
   cfg.output = cfg.output or tmp(".pdf")
   local d = l.new(cfg)
   build(d)
   local ok, msg = d:render()
   return ok, msg, cfg.output
end

-- the text a reader sees: groff's plain text output, all white space as one space
local function visible(build, cfg)
   local _, _, _, file = roff(build, cfg)
   local out = run("groff -Tascii -P-cbou -ms -t -e '" .. file .. "'")
   return (out:gsub("%s+", " "))
end

-- the font and color of every word, from groff's intermediate output, e.g.
-- Words["E"] == "f5 md": font at position 5, default color
local function looks(build)
   local _, _, _, file = roff(build)
   local Font, Color, Words = "", "", {}
   for l in run("groff -Tpdf -Z -ms '" .. file .. "'"):gmatch("[^\n]+") do
      local line = l:gsub("^w", "") -- w (word space) can precede a command
      if line:match("^f%d+$") then
         Font = line
      elseif line:match("^m") then
         Color = line
      elseif line:match("^t") then
         Words[line:sub(2)] = Font .. " " .. Color
      end
   end
   return Words
end

-- the options lroff passes to groff for preprocessors and images, from the
-- first line of a roff file
local function flags(text)
   local Line  = text:match("with: ([^\n]*)") or ""
   local Found = {}
   for _,f in ipairs{ "-U", "-e", "-t", "-p", "-G", "-j" } do
      if contains(Line, " " .. f .. " ") then table.insert(Found, f) end
   end
   return table.concat(Found, " ")
end

local function mediabox(file)
   return (readfile(file) or ""):match("/MediaBox%s*%[%s*([%d%.]+%s+[%d%.]+%s+[%d%.]+%s+[%d%.]+)")
end

-- >>>

section "text reaches the page as typed" -- <<<
-- a leading dot or apostrophe would be a roff command, a backslash an escape,
-- and double quotes end a macro argument

local T = [[.dot \ "q" 'apo]]

local Calls =
{
   { "paragraph()",    function(d) d:paragraph(T) end },
   { "fparagraph()",   function(d) d:fparagraph(T) end },
   { "hparagraph()",   function(d) d:hparagraph(T) end },
   { "quote()",        function(d) d:quote(T) end },
   { "qparagraph()",   function(d) d:qparagraph(T) end },
   { "text()",         function(d) d:text(T) end },
   { "subheading()",   function(d) d:subheading(T) end },
   { "title()",        function(d) d:title(T) end },
   { "author()",       function(d) d:title "x"; d:author(T) end },
   { "institution()",  function(d) d:title "x"; d:author "y"; d:institution(T) end },
   { "abstract()",     function(d) d:title "x"; d:abstract(T) end },
   { "code()",         function(d) d:code(T) end },
   { "roman()",        function(d) d:roman(T) end },
   { "bold()",         function(d) d:bold(T) end },
   { "italic()",       function(d) d:italic(T) end },
   { "bolditalic()",   function(d) d:bolditalic(T) end },
   { "mono()",         function(d) d:mono(T) end },
   { "underline()",    function(d) d:underline(T) end },
   { "boxed()",        function(d) d:boxed(T) end },
   { "larger()",       function(d) d:larger(T) end },
   { "smaller()",      function(d) d:smaller(T) end },
   { "super()",        function(d) d:paragraph "x"; d:super(T) end },
   { "sub()",          function(d) d:paragraph "x"; d:sub(T) end },
   { "table()",        function(d) d:table{ { "head" }, { T } } end },
   { "date()",         function(d) d:date(T); d:paragraph "x" end },
   { "setdate()",      function(d) d:setdate(T); d:paragraph "$(DY)" end },
   { "setcolor()",     function(d) d:setcolor("red", T) end },
   { "setfillcolor()", function(d) d:setfillcolor("red", T) end },
}
for level = 1, 9 do
   table.insert(Calls, { "heading" .. level .. "()", function(d) d["heading" .. level](d, T) end })
end
for _,name in ipairs{ "list", "blist", "hlist", "nlist", "Nlist", "alist", "Alist", "rlist", "Rlist", "dlist", "Dlist" } do
   table.insert(Calls, { name .. "() with sub list", function(d) d[name](d, { "x", { T } }) end })
end
for _,style in ipairs{ "bo", "it", "bi", "mo", "ul", "bx", "l1", "s1", "sp", "sb" } do
   table.insert(Calls, { "in-text style !" .. style .. "()", function(d) d:paragraph("!" .. style .. "(" .. T .. ")") end })
end
table.insert(Calls, { "in-text color #red()", function(d) d:paragraph("#red(" .. T .. ")") end })

for _,c in ipairs(Calls) do
   -- in plain text, underlines and boxes are drawn with - + | characters
   local Seen = visible(c[2]):gsub("[-+|]", " "):gsub("%s+", " ")
   check(c[1], contains(Seen, T), "page shows: " .. Seen)
end

-- the table of contents repeats the heading text
local Seen = visible(function(d) d:heading1(T) end, { toc = true })
check("heading1() with table of contents", occurrences(Seen, T) == 2, "page shows: " .. Seen)

Seen = visible(function(d) d:title "Tt"; d:author "Aa"; d:author "Bb"; d:paragraph "[$(TN)] [$(AN)] $(5) $(XY) costs $(10)" end)
check("$(TN) and $(AN) are replaced, other $() stay as typed", contains(Seen, "[Tt] [Aa, Bb] $(5) $(XY) costs $(10)"), "page shows: " .. Seen)

Seen = visible(function(d) d:paragraph "a !xx(unknown) b" end)
check("unknown in-text style stays as typed", contains(Seen, "a !xx(unknown) b"), "page shows: " .. Seen)
-- >>>

section "nested in-text styles restore font and color" -- <<<
-- groff remembers only one previous font and color, see stylize() in lroff.lua

-- all words must exist, e.g. "b" does not if !it(b) is printed as typed
local function words(W, ...)
   for _,w in ipairs{...} do
      if not W[w] then return false end
   end
   return true
end

local W = looks(function(d) d:paragraph "X !bo(a !it(b) c) E" end)
check("!bo(a !it(b) c): a and c bold, b italic", words(W, "X", "a", "b", "c", "E") and W.a ~= W.X and W.c == W.a and W.b ~= W.a and W.b ~= W.X)
check("!bo(a !it(b) c): text after it as before it", W.E == W.X, "X: " .. tostring(W.X) .. ", E: " .. tostring(W.E))

W = looks(function(d) d:paragraph "F #red(r #blue(b) r2) G" end)
check("#red(r #blue(b) r2): r and r2 red, b blue", words(W, "F", "r", "b", "r2", "G") and W.r ~= W.F and W.r2 == W.r and W.b ~= W.r)
check("#red(r #blue(b) r2): text after it as before it", W.G == W.F, "F: " .. tostring(W.F) .. ", G: " .. tostring(W.G))

W = looks(function(d) d:paragraph "H #red(!bo(#blue(x) y)) I" end)
check("#red(!bo(#blue(x) y)): x and y differ, both differ from H", words(W, "H", "x", "y", "I") and W.x ~= W.y and W.x ~= W.H and W.y ~= W.H)
check("#red(!bo(#blue(x) y)): text after it as before it", W.I == W.H, "H: " .. tostring(W.H) .. ", I: " .. tostring(W.I))

W = looks(function(d) d:paragraph "J"; d:setcolor("green", "g #red(r) g2"); d:paragraph "K" end)
check("setcolor() with in-text color: g and g2 green, r red", words(W, "J", "g", "r", "g2", "K") and W.g ~= W.J and W.g2 == W.g and W.r ~= W.g)
check("setcolor() with in-text color: text after it as before it", W.K == W.J, "J: " .. tostring(W.J) .. ", K: " .. tostring(W.K))
-- >>>

section "rule checks" -- <<<
-- the warnings name the file and line of the wrong call; every build
-- function returns the line of the call that must be reported

local function rule(name, expected, build)
   local Line
   local _, ok, msg = roff(function(d) Line = build(d) end)
   local Where = Line and ("test.lua:" .. Line .. ": ") or ""
   check(name, ok and contains(msg, Where .. expected), "messages: " .. tostring(msg))
end

local function line() return debug.getinfo(2, "l").currentline end

rule("report() after title()", "report() must be called first",
   function(d) d:title "T"; d:report() return (line()) end) -- () prevents a tail call, which would hide the line
rule("report() after text", "report() must be called first",
   function(d) d:paragraph "P"; d:report() return (line()) end) -- () prevents a tail call, which would hide the line
rule("title() twice", "title() can only be called once",
   function(d) d:title "T"; d:title "T2" return (line()) end) -- () prevents a tail call, which would hide the line
rule("author() before title()", "author() needs title() before it",
   function(d) d:author "A" local n = line(); d:title "T" return n end)
rule("institution() without author()", "institution() needs author() before it",
   function(d) d:title "T"; d:institution "I" return (line()) end) -- () prevents a tail call, which would hide the line
rule("abstract() before title()", "abstract() needs title() before it",
   function(d) d:abstract "A" return (line()) end) -- () prevents a tail call, which would hide the line
rule("abstract() twice", "abstract() can only be called once",
   function(d) d:title "T"; d:abstract "A"; d:abstract "B" return (line()) end) -- () prevents a tail call, which would hide the line
rule("title() after paragraph()", "title() must be called before any text, but paragraph() was called before",
   function(d) d:paragraph "P"; d:title "T" return (line()) end) -- () prevents a tail call, which would hide the line
rule("author() after blist(), the name of the user's call", "author() must be called before any text, but blist() was called before",
   function(d) d:title "T"; d:blist { "x" }; d:author "A" return (line()) end) -- () prevents a tail call, which would hide the line
rule("title() after setcolor() with text", "title() must be called before any text, but setcolor() was called before",
   function(d) d:setcolor("red", "x"); d:title "T" return (line()) end) -- () prevents a tail call, which would hide the line
rule("report() without title()", "report() needs a title()",
   function(d) d:report(); d:paragraph "P" end)

local _, ok, msg = roff(function(d)
   d:report(); d:title "T"; d:author "A"; d:institution "I"; d:abstract "B"; d:heading1 "H"; d:paragraph "P"
end)
check("correct order: no warnings", ok and msg == "", "messages: " .. tostring(msg))

_, ok, msg = roff(function(d)
   d:setdate(); d:date(); d:defcolor("x", "#123456"); d:setcolor "red"; d:nocolor(); d:larger(); d:normal()
   d:raw ".\\\" a comment"
   d:title "T"; d:paragraph "P"
end)
check("calls without text before title(): no warnings", ok and msg == "", "messages: " .. tostring(msg))
-- >>>

section "groff options" -- <<<

local function cmd(build, cfg) return flags((roff(build, cfg))) end

check("plain text: no preprocessors", cmd(function(d) d:paragraph "x" end) == "")
check("macros in user text are not detected", cmd(function(d) d:paragraph ".TS\n.EQ\n.PS\n.G1\n.cstart"; d:code ".TS\n.EQ" end) == "")
check("table(): -t", cmd(function(d) d:table { { "a" } } end) == "-t")
check("math(): -e", cmd(function(d) d:math "x sup 2" end) == "-e")
check("image(): -U", cmd(function(d) d:image "helloworld.eps" end) == "-U")
check("raw() with .PS: -p", cmd(function(d) d:raw "\n.PS\nbox\n.PE\n" end) == "-p")
check("raw() with .G1: -G", cmd(function(d) d:raw "\n.G1\n0 0\n.G2\n" end) == "-G")
check("raw() with .cstart: -j", cmd(function(d) d:raw "\n.cstart\nCH3\n.cend\n" end) == "-j")
check("raw() with .TSX is not a table", cmd(function(d) d:raw "\n.TSX x\n" end) == "")

local Text = roff(function(d) d:paragraph "x" end, { paper = "a4", groff = "mygroff", groffoptions = "-rPS=14 -dfoo=bar" })
local Line = Text:match("with: ([^\n]*)") or ""
check("paper, groff and groffoptions (string) in the command", contains(Line, "'mygroff' -Tpdf") and contains(Line, "'-dpaper=a4' '-P-pa4' -rPS=14 -dfoo=bar"), Line)

local Sizes = { default = "0 0 612 792", a4 = "0 0 595 842", a4l = "0 0 842 595", a5 = "0 0 420 595" }
for _,p in ipairs{ "default", "a4", "a4l", "a5" } do
   local ok, msg, file = pdf(function(d) d:paragraph "x" end, { paper = (p ~= "default") and p or nil })
   check("paper " .. p .. ": page size " .. Sizes[p], ok and mediabox(file) == Sizes[p], tostring(mediabox(file)) .. " " .. tostring(msg))
end

ok, msg = pdf(function(d) d:raw "\n.tm received: [\\*[myval]]\n"; d:paragraph "x" end, { groffoptions = { [[-dmyval=My $HOME 'Report' "x"]] } })
check("groffoptions (table): a value with spaces and quotes arrives unchanged", ok and contains(msg, 'received: [My $HOME \'Report\' "x"]\n'), msg)

-- the command in the first line of a roff file creates the PDF
local File = tmp(".roff")
Text = roff(function(d) d:table { { "a" } }; d:math "x"; d:image "helloworld.eps" end, { output = File })
remember(File:gsub("%.roff$", ".img1.pdf"))
local Pdf = remember(File:gsub("%.roff$", ".pdf"))
local Out = run(Text:match("with: ([^\n]*)") or "false")
check("the command in the roff file creates the PDF", contains(readfile(Pdf), "%PDF") and Out == "", Out)
-- >>>

section "header and footer" -- <<<

local function pages(d) -- a document with two pages
   d:title "My Title"
   d:paragraph "Text on page one."
   d:newpage()
   d:paragraph "Text on page two."
end

Seen = visible(pages)
check("default: page number in the header, not on page 1", contains(Seen, "-2-") and not contains(Seen, "-1-"), "page shows: " .. Seen)

Seen = visible(pages, { header = { left = T, right = "!bo(bold) $(TN)" }, footer = { center = "Page $(PN)" } })
check("header: text as typed, styles and $(TN), the center keeps the page number", contains(Seen, T .. " -2- bold My Title"), "page shows: " .. Seen)
check("footer: $(PN) is the number of each page", contains(Seen, "Page 1") and contains(Seen, "Page 2"), "page shows: " .. Seen)

Seen = visible(pages, { header = { center = "" } })
check("header center \"\" removes the page number", not contains(Seen, "-2-"), "page shows: " .. Seen)

Seen = visible(pages, { header = { center = "- $(PN) -" }, firstpageheader = true })
check("firstpageheader: the header also on page 1", contains(Seen, "- 1 -") and contains(Seen, "- 2 -"), "page shows: " .. Seen)

local Text, ok, msg = roff(function(d) d:report(); pages(d) end, { header = { left = "L", right = "R" }, firstpageheader = true })
check("with report(): no warnings", ok and msg == "", msg)
Seen = visible(function(d) d:report(); pages(d) end, { header = { left = "L", right = "R" }, firstpageheader = true })
check("with report(): the header on the first page after the cover", contains(Seen, "L -1- R") and contains(Seen, "L -2- R"), "page shows: " .. Seen)
-- >>>

section "errors" -- <<<

ok, msg = pdf(function(d) d:paragraph "x" end, { format = "html" })
check("unknown format", not ok and contains(msg, "unknown format 'html'"), msg)

ok, msg = pdf(function(d) d:paragraph "x" end, { groff = "/no/such/groff" })
check("groff program not found", not ok and contains(msg, "groff failed"), msg)

ok, msg = pdf(function(d) d:paragraph "x" end, { groffoptions = { "--no-such-option" } })
check("unknown groff option", not ok and contains(msg, "groff failed"), msg)

ok, msg = pdf(function(d) d:image "no_such_image.png" end)
check("missing image", not ok and contains(msg, "image file 'no_such_image.png' not found"), msg)

ok, msg = pdf(function(d) d:image "my image.pdf" end)
check("image path with spaces", not ok and contains(msg, "contains spaces"), msg)

local Broken = tmp(".png")
writefile(Broken, "not an image")
ok, msg = pdf(function(d) d:image(Broken) end)
check("broken image", not ok and contains(msg, "is it a valid image?"), msg)

local Old = tmp(".pdf")
writefile(Old, "OLD")
pdf(function(d) d:image "no_such_image.png" end, { output = Old })
check("existing output is not changed when an image is missing", readfile(Old) == "OLD")
pdf(function(d) d:paragraph "x" end, { output = Old, groffoptions = { "--no-such-option" } })
check("existing output is not changed when groff fails", readfile(Old) == "OLD")
-- >>>

section "images and files" -- <<<

ok, msg, File = pdf(function(d) d:image("helloworld.eps", { width = "2i" }); d:image("helloworld.png", { height = "1i" }) end)
check("EPS and PNG images", ok and msg == "" and contains(readfile(File), "%PDF"), msg)

-- format roff keeps the converted images next to the roff file, spaces in its name become _
File = tmp(" my doc.roff")
ok, msg = select(2, roff(function(d) d:image "helloworld.eps"; d:image "helloworld.png" end, { output = File }))
local Img1 = remember(File:gsub(" my doc%.roff$", "_my_doc.img1.pdf"))
local Img2 = remember(File:gsub(" my doc%.roff$", "_my_doc.img2.pdf"))
check("format roff: converted images next to the roff file", ok and exists(Img1) and exists(Img2), tostring(msg))

local d = l.new { format = "roff", output = tmp(".roff"), toc = true }
d:heading1 "H"
d:render()
d:render()
check("render() twice: one table of contents", occurrences(readfile(d.Config.output), "\n.TC\n") == 1)

-- temporary files: the roff file, groff's messages and PDF, the converted images
local Work = tmp()
local Files = { Work, Work .. ".err", Work .. ".pdf", Work .. ".img1.pdf" }
pdf(function(d) d:image "helloworld.eps" end, { tmpfile = Work })
local Left = {}
for _,f in ipairs(Files) do if exists(f) then table.insert(Left, f) end end
check("temporary files are removed", #Left == 0, table.concat(Left, "\n"))

Work = tmp()
Files = { Work, Work .. ".err", Work .. ".pdf", Work .. ".img1.pdf" }
pdf(function(d) d:image "helloworld.eps" end, { tmpfile = Work, keep = true })
local Missing = {}
for _,f in ipairs(Files) do
   remember(f)
   if not exists(f) then table.insert(Missing, f) end
end
check("keep = true keeps the temporary files", #Missing == 0, table.concat(Missing, "\n"))
-- >>>

for _,f in ipairs(Created) do os.remove(f) end

print(string.format("\n%d checks passed, %d failed", Passed, Failed))

-- PART 2: VISUAL CHECKS, see test.pdf

print("\n== visual checks: see test.pdf")

local d = l.new({
   toc    = true, -- for the heading test
   output = "test.pdf",
   header = { left = "lroff Test Cases", right = "$(DY)" },
   footer = { center = "Page $(PN)" },
   firstpageheader = true,
})

d:report() -- tests the cover page, must come first

d:title "lroff Test Cases"

d:author "Marco Trosi"

d:abstract "Every test says what you should see. If the output differs, something is broken."

d:heading1 "Header and Footer"

d:paragraph [[Expected: the cover page has no header and footer. Every other page, also page 1, has "lroff Test Cases" at the top left, the page number at the top center and today's date at the top right, and "Page" with the page number at the bottom. The pages of the table of contents at the end are numbered i, ii, ...]]

d:heading1 [[Heading with "Quotes" and a \ Backslash]]

d:paragraph [[Expected: the heading above and its entry in the table of contents show "Quotes" in double quotes and a backslash.]]

d:heading1 "Special Characters in Text"

d:paragraph [[Expected: the next paragraph shows all quotes and backslashes as typed. Its three source lines are joined like in any paragraph, but the parts starting with a dot and with an apostrophe must be visible.]]

d:paragraph [[Double quotes "like this", a single backslash \ and C escapes like \n, \t and \\ appear as typed.
.This line starts with a dot.
'This line starts with an apostrophe.]]

d:paragraph [[Expected: the next line is bold and shows "quoted" in double quotes and a backslash before the word backslash.]]

d:bold [[bold "quoted" text with a \backslash]]

d:paragraph [[Expected: in-text styles keep quotes and backslashes: !bo(say "hi"), !it(C:\Users\demo) and !mo(printf("%d\n", x)).]]

d:heading1 "Spacing around In-Text Styles"

d:paragraph [[Expected: a space after every superscript and subscript, and no space before commas, periods or semicolons.]]

d:paragraph [[x!sp(2) + y!sp(2) = z!sp(2) and H!sb(2)O is water. Words in !bo(bold), !it(italic), !bi(bold italic), !mo(mono). Text can be !l1(larger); or !s1(smaller). Also !ul(underlined), !bx(boxed); and !ul(again).]]

d:heading1 "Source Code"

d:paragraph [[Expected: nine lines exactly as typed, none joined, with backslashes, the leading dot, and a straight (not curly) apostrophe. In the code, the characters - ^ ~ ` stay as they are.]]

d:code
[[
#include <stdio.h>
int main(void)
{
    printf("hello\tworld\n");
.this line starts with a dot
'and this one with an apostrophe
    return x^2 - ~y; // `tick`
}
/* end */]]

d:heading1 "Lists"

d:paragraph [[Expected: three bullets showing a backslash, a leading dot, and "quotes" with the word bold in bold.]]

d:blist
{
   [[a backslash \ in a list]],
   ".starts with a dot",
   [[item with "quotes" and !bo(bold)]],
}

d:heading1 "Number Lists with Leading Zeros"

d:paragraph [[Expected: the first list is numbered 1) to 9) without leading zeros, and its sub list 1) to 2). The second list is numbered 01) to 10).]]

d:Dlist
{
   "one", "two", "three", "four", "five", "six", "seven", "eight", "nine",
   { "sub one", "sub two" },
}

d:Dlist
{
   "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten",
}

d:heading1 "Tables"

d:paragraph [[Expected: every cell in the left column shows exactly what the right column describes. The table spans the full width, and the text of every cell starts right at the left border of its cell.]]

d:table
{
   { "Input"       , "Expected"                    },
   { [["quoted"]]  , "word in double quotes"       },
   { [[C:\path]]   , "backslash between C: and path" },
   { ".dot"        , "leading dot visible"          },
   { "!bo(bold)"   , "the word bold in bold"        },
}

d:heading1 "Image with Height Only"

d:paragraph [[Expected: the image is 1 inch (2.54 cm) high, with its original proportions: wider than high.]]

d:image("helloworld.eps", {height="1i"})

d:heading1 "PNG Image"

d:paragraph [[Expected: the same image as in the previous test, 1 inch high, but from the file helloworld.png. It is converted to PDF with ImageMagick, GraphicsMagick or, on macOS, sips.]]

d:image("helloworld.png", {height="1i"})

d:heading1 "Fill Color"

d:paragraph [[Expected: the first ellipse is lime. The second ellipse is lime too, not pink, because setfillcolor() with a text restores the previous fill color after the text. The third ellipse is black, because nofillcolor() switches back to the default color.]]

d:setfillcolor "lime"
d:raw "\n.sp 0.3i\n\\D'E 0.8i 0.4i'\n.sp 0.3i"
d:setfillcolor("pink", "This text is written while the fill color is pink.")
d:raw "\n.sp 0.3i\n\\D'E 0.8i 0.4i'\n.sp 0.3i"
d:nofillcolor()
d:raw "\n.sp 0.3i\n\\D'E 0.8i 0.4i'\n.sp 0.3i"

d:heading1 "Date and Document Strings"

d:paragraph [[Expected: each value after the colon is filled in, and the last item is printed as typed.]]

d:blist
{
   "date: $(DY)",
   "month: $(MO)",
   "year: $(YR)",
   "weekday: $(DW)",
   "title: $(TN)",
   "author: $(AN)",
   "not a known name, stays as typed: $(5) and $(XY)",
}

d:heading1 "Nested In-Text Styles"

d:paragraph [[Expected: every word looks like it says. The words "normal" are upright and black, also after the nested styles.]]

d:paragraph [[normal !bo(bold !it(italic) bold) normal #red(red #blue(blue) red) normal #red(!bo(red-bold #blue(blue-bold) red-bold)) normal]]

d:heading1 "Text Color"

d:paragraph [[Expected: every word has the color it says. The third paragraph is blue again, because setcolor() with a text restores the color from before, also when the text contains an in-text color. The last paragraph is black.]]

d:setcolor "blue"
d:paragraph "blue blue #red(red) blue"
d:paragraph ""
d:setcolor("green", "green green #red(red) green")
d:paragraph "blue again"
d:nocolor()
d:paragraph "black"

d:heading1 "Table with Options and Special Entries"

d:paragraph [[Expected: a box around the table, no lines between the columns, a single line below the header and a double line between "one" and "two". The table is only as wide as its content. In the source the cells are separated by semicolons.]]

d:table({ { "Name", "Value" }, { "_" }, { "one", "1" }, { "=" }, { "two", "2" } }, { options = "box tab(;)" })

d:heading1 "Image with Width and Height"

d:paragraph [[Expected: the image is at the right margin and 0.5 inch high. The height limits the size, because a width of 3 inches would make it higher.]]

d:image("helloworld.png", { width = "3i", height = "0.5i", align = "right" })

local ok, msg = d:render()

if msg and msg ~= "" then io.stderr:write(msg) end -- errors or warnings

print(ok and "test.pdf written" or "test.pdf NOT written")

os.exit((ok and Failed == 0) and 0 or 1)
