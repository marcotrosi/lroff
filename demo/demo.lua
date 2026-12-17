l = require "lroff"

local d = l.new({toc=true}) -- create a new document

d:report() -- cover page with title, author and abstract

d:setdate()

d:title "My First LRoff Document" -- set the document title

d:author "Marco Trosi" -- add the authors name

d:institution "University of Computer Science" -- add an institution

d:abstract("This is the abstract text that gives a short content description.", true) -- add abstract text, do not add ABSTRACT heading

d:heading1 "Paragraphs" -- add level 1 heading

d:heading2 "No Indentation Paragraph"

d:paragraph [[sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed
diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata
sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod
tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores
et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet.]]

d:heading2 "First Line Indentation Paragraph"

d:fparagraph [[sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed
diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata
sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod
tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores
et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet.]]

d:heading2 "Hanging Indentation Paragraph"

d:hparagraph [[sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed
diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata
sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod
tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores
et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet.]]

d:heading1 "Quotes"

d:quote [[sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed
diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata
sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod
tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores
et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet.]]

d:qparagraph [[sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed
diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata
sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod
tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores
et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet.]]

d:newpage()

d:heading1 "Lists"

d:heading2 "Lists with given Marker"

d:list
{
   "one", "two",
   {
      "three one",
      "three two",
      {
         "abc",
         "def",
         "ghi",
      },
      "eins",
   }
}

d:heading2 "Bullet List"

d:blist
{
   "one", "two",
   {
      "three one",
      "three two",
      {
         "abc",
         "def",
         "ghi",
      },
      "eins",
   }
}

d:heading2 "Hyphen List"

d:hlist
{
   "one", "two",
   {
      "three one",
      "three two",
      {
         "abc",
         "def",
         "ghi",
      },
      "eins",
   }
}

d:heading2 "Numbered Lists"

d:heading3 "Single-Level Numbered Lists"

d:nlist
{
   "one", "two",
   {
      "three one",
      "three two",
      {
         "abc",
         "def",
         "ghi",
      },
      "eins",
   }
}

d:heading3 "Multi-Level Numbered Lists"

d:Nlist
{
   "one", "two",
   {
      "three one",
      "three two",
      {
         "abc",
         "def",
         "ghi",
      },
      "eins",
   }
}

d:heading2 "Alphabetic Lists"

d:heading3 "Lower Case Alphabetic Lists"

d:alist
{
   "one", "two",
   {
      "three one",
      "three two",
      {
         "abc",
         "def",
         "ghi",
      },
      "eins",
   }
}

d:heading3 "Upper Case Alphabetic Lists"

d:Alist
{
   "one", "two",
   {
      "three one",
      "three two",
      {
         "abc",
         "def",
         "ghi",
      },
      "eins",
   }
}

d:heading2 "Roman Number Lists"

d:heading3 "Lower Case Roman Number Lists"

d:rlist
{
   "one", "two",
   {
      "three one",
      "three two",
      {
         "abc",
         "def",
         "ghi",
      },
      "eins",
   }
}

d:heading3 "Upper Case Roman Number Lists"

d:Rlist
{
   "one", "two",
   {
      "three one",
      "three two",
      {
         "abc",
         "def",
         "ghi",
      },
      "eins",
   }
}

d:heading2 "Number Lists wit parentheses"

d:heading3 "Number Lists"

d:dlist
{
   "one", "two",
   {
      "three one",
      "three two",
      {
         "abc",
         "def",
         "ghi",
      },
      "eins",
   }
}

d:heading3 "Upper Case Roman Number Lists"

d:Dlist
{
   "one", "two",
   {
      "three one",
      "three two",
      {
         "abc",
         "def",
         "ghi",
      },
      "eins",
   }
}


d:heading2 "Source Code"

d:code
[[
function printHelloWorld()
   print("hello world")
 end]]

d:heading2 "Images"

d:image("helloworld.eps", {width="3i", align="3c"})

d:heading2 "Math"

d:math [[s = sqrt { { sum from i=1 to N ( x sub i - x bar ) sup 2 } over { N - 1 } }]]

d:heading2 "Tables"

d:table
{
   { "row1 col1" , "row1 col2" , "row1 col3" } , 
   { "row2 col1" , "row2 col2" , "row2 col3" } , 
   { "row3 col1" , "row3 col2" , "row3 col3" } , 
}

d:heading2 "Text Formatting"

d:paragraph [[new paragraph !bo(bold text) and !it(italic text) but also !bi(bold italic text), and some crazy !ul(underlined) text
and even !mo(mono font) text, and not to mentioned the almost magic !bx(boxed text), bonkers. 2!sp(3) and foo!sb(bar), and like in
Alice in Wonderland the text can become !l1(bigger) and !l2(bigger) and !l3(bigger), or !s1(smaller)]]

d:bold "bold text"               -- !bo()
d:italic "italic text"           -- !it()
d:bolditalic "bolditalic text"   -- !bi()
d:underline "underlinded text"   -- !ul()
d:mono "monofont text"           -- !mo()
d:boxed "boxed text"             -- !bx()
d:larger "larger text"           -- !lx() -> x=1-9
d:smaller "smaller text"         -- !sx() -> x=1-9
d:super "superscript"            -- !sp()
d:sub "subscript"                -- !sb()

d:heading2 "Colors"
d:heading3 "Defining Colors"
d:defcolor("red", "#FF0000")
d:defcolor("green", {0, 1, 0})
d:defcolor("blue", "#0000FF")

-- d:text "\n.gcolor red\nfoobar\n.gcolor\n"

d:heading3 "Using Defined Colors"
d:paragraph "a very"
d:setcolor "red"
d:raw "red"
d:nocolor()
d:raw "red and a very"
d:setcolor("green", "green")
d:raw "green"

d:paragraph [[some text may have colored words like #pink(!bo(RED)) !bo(#120(GREEN)) #blue(BLUE).]]

d:heading2 "Drawings"
d:raw [[
.PS
box "box";
move;
line "line" "";
move;
arrow "arrow" "";
move;
circle "circle";
box width 1 height 1 shaded "fuchsia";
move;
ellipse "ellipse";
move;
arc; down; move; "arc"
.PE
]]

d:heading2 "Graphs"

d:raw [[
.G1
frame ht 1 wid 3
draw solid
pi = atan2(0,-1)
for i from 0 to 2* pi by .1 do { next at i, sin(i); }
.G2
]]

d:newpage()

d:heading1 "Test Cases"

d:paragraph [[Every test says what you should see. If the output differs, something is broken.]]

d:heading2 [[Heading with "Quotes" and a \ Backslash]]

d:paragraph [[Expected: the heading above and its entry in the table of contents show "Quotes" in double quotes and a backslash.]]

d:heading2 "Special Characters in Text"

d:paragraph [[Expected: the next paragraph shows all quotes and backslashes as typed. Its three source lines are joined like in any paragraph, but the parts starting with a dot and with an apostrophe must be visible.]]

d:paragraph [[Double quotes "like this", a single backslash \ and C escapes like \n, \t and \\ appear as typed.
.This line starts with a dot.
'This line starts with an apostrophe.]]

d:paragraph [[Expected: the next line is bold and shows "quoted" in double quotes and a backslash before the word backslash.]]

d:bold [[bold "quoted" text with a \backslash]]

d:paragraph [[Expected: in-text styles keep quotes and backslashes: !bo(say "hi"), !it(C:\Users\demo) and !mo(printf("%d\n", x)).]]

d:heading2 "Spacing around In-Text Styles"

d:paragraph [[Expected: a space after every superscript and subscript, and no space before commas, periods or semicolons.]]

d:paragraph [[x!sp(2) + y!sp(2) = z!sp(2) and H!sb(2)O is water. Words in !bo(bold), !it(italic), !bi(bold italic), !mo(mono). Text can be !l1(larger); or !s1(smaller). Also !ul(underlined), !bx(boxed); and !ul(again).]]

d:heading2 "Source Code"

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

d:heading2 "Lists"

d:paragraph [[Expected: three bullets showing a backslash, a leading dot, and "quotes" with the word bold in bold.]]

d:blist
{
   [[a backslash \ in a list]],
   ".starts with a dot",
   [[item with "quotes" and !bo(bold)]],
}

d:heading2 "Number Lists with Leading Zeros"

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

d:heading2 "Tables"

d:paragraph [[Expected: every cell in the left column shows exactly what the right column describes. The table spans the full width, and the text of every cell starts right at the left border of its cell.]]

d:table
{
   { "Input"       , "Expected"                    },
   { [["quoted"]]  , "word in double quotes"       },
   { [[C:\path]]   , "backslash between C: and path" },
   { ".dot"        , "leading dot visible"          },
   { "!bo(bold)"   , "the word bold in bold"        },
}

d:heading2 "Image with Height Only"

d:paragraph [[Expected: the image is 1 inch (2.54 cm) high, with the same proportions as the image in the Images section.]]

d:image("helloworld.eps", {height="1i"})

d:heading2 "PNG Image"

d:paragraph [[Expected: the same image as above, 1 inch high, but from the file helloworld.png. It is converted to PDF with ImageMagick, GraphicsMagick or, on macOS, sips.]]

d:image("helloworld.png", {height="1i"})

d:heading2 "Fill Color"

d:paragraph [[Expected: the first ellipse is lime. The second ellipse is lime too, not pink, because setfillcolor() with a text restores the previous fill color after the text. The third ellipse is black, because nofillcolor() switches back to the default color.]]

d:setfillcolor "lime"
d:raw "\n.sp 0.3i\n\\D'E 0.8i 0.4i'\n.sp 0.3i"
d:setfillcolor("pink", "This text is written while the fill color is pink.")
d:raw "\n.sp 0.3i\n\\D'E 0.8i 0.4i'\n.sp 0.3i"
d:nofillcolor()
d:raw "\n.sp 0.3i\n\\D'E 0.8i 0.4i'\n.sp 0.3i"

d:heading2 "Date and Document Strings"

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

d:subheading "Annex"

d:paragraph [[The document date is $(DY).]]


local ok, msg = d:render() -- create PDF

if msg and msg ~= "" then io.stderr:write(msg) end -- errors or groff warnings

os.exit(ok and 0 or 1)

