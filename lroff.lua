#!/usr/bin/env lua

local lroff = {}
local funcs = {}

local color = -- <<<
{
    ["navy"]         = "#0945BC",
    ["ocean"]        = "#105CFB",
    ["steel"]        = "#A7C5FD",
    ["petrol"]       = "#1380BC",
    ["azure"]        = "#1DADFC",
    ["sky"]          = "#A7E2FD",
    ["sea"]          = "#1FBFBD",
    ["aqua"]         = "#29ECFD",
    ["baby"]         = "#A9F7FE",
    ["emerald"]      = "#1DBF83",
    ["turquoise"]    = "#2CFED3",
    ["tiffany"]      = "#A9FEF0",
    ["gras"]         = "#1CBD48",
    ["slime"]        = "#29FD3E",
    ["mint"]         = "#A8FEB6",
    ["pear"]         = "#91BD24",
    ["lime"]         = "#C0FD33",
    ["apple"]        = "#E9FEAA",
    ["olive"]        = "#BEB626",
    ["lemon"]        = "#FFF636",
    ["butter"]       = "#FFFBAA",
    ["mustard"]      = "#BD8F1F",
    ["honey"]        = "#FED230",
    ["oat"]          = "#FEE8A9",
    ["rust"]         = "#BE4F16",
    ["pumpkin"]      = "#FC6921",
    ["peach"]        = "#FECAA8",
    ["royal"]        = "#BC0711",
    ["cherry"]       = "#FC0D1B",
    ["rose"]         = "#FDA6A7",
    ["bordeaux"]     = "#BD0D60",
    ["pink"]         = "#FC1681",
    ["petals"]       = "#FDA8D2",
    ["purple"]       = "#BC1BBC",
    ["fuchsia"]      = "#FB28FC",
    ["orchid"]       = "#FDA9FD",
    ["obsidian"]     = "#7E1ABD",
    ["violet"]       = "#AA26FB",
    ["lavender"]     = "#E0A9FD",
    ["black"]        = "#000000",
    ["grey1"]        = "#191919",
    ["grey2"]        = "#343434",
    ["grey3"]        = "#4E4E4E",
    ["grey4"]        = "#676767",
    ["grey5"]        = "#808080",
    ["grey6"]        = "#9A9A9A",
    ["grey7"]        = "#B3B3B3",
    ["grey8"]        = "#CCCCCC",
    ["grey9"]        = "#E6E6E6",
    ["white"]        = "#FFFFFF",
    ["red"]          = "#FF0000",
    ["green"]        = "#00FF00",
    ["blue"]         = "#0000FF",
    ["darkred"]      = "#7F0000",
    ["darkgreen"]    = "#007F00",
    ["darkblue"]     = "#00007F",
    ["yellow"]       = "#FFFF00",
    ["cyan"]         = "#00FFFF",
    ["magenta"]      = "#FF00FF",
    ["lightyellow"]  = "#FFFF7F",
    ["lightcyan"]    = "#7FFFFF",
    ["lightmagenta"] = "#FF7FFF",
    ["210"]          = "#FF7F00",
    ["120"]          = "#7FFF00",
    ["012"]          = "#007FFF",
    ["201"]          = "#FF007F",
    ["021"]          = "#00FF7F",
    ["102"]          = "#7F00FF",
    ["211"]          = "#FF7F7F",
    ["121"]          = "#7FFF7F",
    ["112"]          = "#7F7FFF",
    ["101"]          = "#7F007F",
    ["110"]          = "#7F7F00",
    ["011"]          = "#007F7F",
    ["grey"]         = "#7F7F7F",
} -- >>>

-- supporting functions <<<
local function shellquote(s) -- wrap a string in single quotes for the shell
   return "'" .. (tostring(s):gsub("'", [['\'']])) .. "'"
end

local function execute(cmd) -- run a shell command, return true on success (Lua 5.1 - 5.5)
   local a, _, code = os.execute(cmd)
   if type(a) == "number" then return a == 0, a end -- Lua 5.1 / LuaJIT
   return a == true, code
end

local function readfile(path, mode) -- return file content or empty string
   local h = io.open(path, mode or "r")
   if not h then return "" end
   local content = h:read("*a")
   h:close()
   return content
end

local function tmpname() -- unique name for the temporary files of a document
   local name = os.tmpname() -- creates an empty file, which is not needed
   os.remove(name)
   return name
end

-- make user text safe for roff, so that it is printed as it is
--   \       -> \[rs]  otherwise roff would interpret it as escape sequence
--   "       -> \[dq]  otherwise it would end a quoted macro argument or start a comment (\")
--   . or '  at line start -> \&. or \&'  otherwise roff would interpret the line as request
local function escape(s)
   s = tostring(s or "")
   s = s:gsub("\\", "\\[rs]")
   s = s:gsub('"', "\\[dq]")
   s = s:gsub("^([.'])", "\\&%1")
   s = s:gsub("\n([.'])", "\n\\&%1")
   return s
end

-- wrap already escaped text in double quotes, to be used as macro argument
-- macro arguments can not span multiple lines, so newlines become spaces
local function quoted(s)
   return '"' .. (tostring(s or ""):gsub("\n", " ")) .. '"'
end
-- >>>

function funcs.roman(t, s, post, pre) -- <<<
   table.insert(t.Lines, string.format("\n.R %s %s %s", quoted(escape(s)), quoted(escape(post)), quoted(escape(pre))))
end -- >>>

function funcs.bold(t, s, post, pre) -- <<<
   table.insert(t.Lines, string.format("\n.B %s %s %s", quoted(escape(s)), quoted(escape(post)), quoted(escape(pre))))
end -- >>>

function funcs.italic(t, s, post, pre) -- <<<
   table.insert(t.Lines, string.format("\n.I %s %s %s", quoted(escape(s)), quoted(escape(post)), quoted(escape(pre))))
end -- >>>

function funcs.bolditalic(t, s, post, pre) -- <<<
   table.insert(t.Lines, string.format("\n.BI %s %s %s", quoted(escape(s)), quoted(escape(post)), quoted(escape(pre))))
end -- >>>

function funcs.mono(t, s, post, pre) -- <<<
   table.insert(t.Lines, string.format("\n.CW %s %s %s", quoted(escape(s)), quoted(escape(post)), quoted(escape(pre))))
   -- .ds FAM C  for Courier
   -- .ds FAM T  for Times
   -- TODO see manual
end -- >>>

function funcs.underline(t, s, post) -- <<<
   table.insert(t.Lines, string.format("\n.UL %s %s", quoted(escape(s)), quoted(escape(post))))
end -- >>>

function funcs.boxed(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.BX %s", quoted(escape(s))))
end -- >>>

function funcs.larger(t, s, times) -- <<<
   if s then
      table.insert(t.Lines, string.format("\n%s%s\n.NL\n", string.rep(".LG\n", times or 1), escape(s)))
   else
      table.insert(t.Lines, string.format("\n%s", string.rep(".LG\n", times or 1)))
   end
end -- >>>

function funcs.smaller(t, s, times) -- <<<
   if s then
      table.insert(t.Lines, string.format("\n%s%s\n.NL\n", string.rep(".SM\n", times or 1), escape(s)))
   else
      table.insert(t.Lines, string.format("\n%s", string.rep(".SM\n", times or 1)))
   end
end -- >>>

function funcs.normal(t) -- <<<
   table.insert(t.Lines, "\n.NL")
end -- >>>

function funcs.super(t, s) -- <<<
   table.insert(t.Lines, string.format('\\*{%s\\*}', escape(s)))
end -- >>>

function funcs.sub(t, s) -- <<<
   table.insert(t.Lines, string.format('\\*<%s\\*>', escape(s)))
end -- >>>

-- in-text formatting <<<
-- Inline styles use roff escapes instead of macros, so they do not start a new
-- line and the spaces and punctuation around them stay as they are.
local StyleFuncs =
{
   ['sp'] = function(s) return string.format('\\*{%s\\*}', s) end,
   ['sb'] = function(s) return string.format('\\*<%s\\*>', s) end,
   ['l1'] = function(s) return string.format('\\s[+2]%s\\s[-2]', s) end,
   ['l2'] = function(s) return string.format('\\s[+4]%s\\s[-4]', s) end,
   ['l3'] = function(s) return string.format('\\s[+6]%s\\s[-6]', s) end,
   ['s1'] = function(s) return string.format('\\s[-2]%s\\s[+2]', s) end,
   ['s2'] = function(s) return string.format('\\s[-4]%s\\s[+4]', s) end,
   ['s3'] = function(s) return string.format('\\s[-6]%s\\s[+6]', s) end,
   ['ul'] = function(s) return string.format('\\*[lroff*ul "%s"]', s) end, -- strings defined in lroff.new()
   ['bx'] = function(s) return string.format('\\*[lroff*bx "%s"]', s) end,
}

-- inline versions of the ms macros .UL and .BX, as strings with argument,
-- so that they can be used within a line like the other in-text styles
local Preamble = [==[
.ds lroff*ul \Z'\\$1'\v'.25m'\D'l \w'\\$1'u 0'\v'-.25m'
.ds YR \n[year]
.ds lroff*dw1 Sunday
.ds lroff*dw2 Monday
.ds lroff*dw3 Tuesday
.ds lroff*dw4 Wednesday
.ds lroff*dw5 Thursday
.ds lroff*dw6 Friday
.ds lroff*dw7 Saturday
.ds DW \*[lroff*dw\n[dw]]
.ds TN
.ds AN
.ds PN \\n[%]
.ds lroff*bx \Z'\v'.25m'\D'l 0 -1m'\D'l \w'\\$1'u+.4m 0'\D'l 0 1m'\D'l -\w'\\$1'u-.4m 0''\Z'\h'.2m'\\$1'\h'\w'\\$1'u+.4m'
]==] -- [==[ because the text contains ]]

-- fonts of the in-text styles; they are not in StyleFuncs, because nesting
-- needs special care, see stylize()
local Fonts = { bo = "B", it = "I", bi = "BI", mo = "CR" } -- CR = Courier Roman

-- \f[P] and \m[] return to the previous font and color, but groff remembers
-- only one, so a style nested in one of the same kind, e.g. !bo(a !it(b) c),
-- would restore the wrong font at its end; therefore the outer one is closed
-- before and opened again after the inner one, so that every switch is a
-- simple on/off pair: \f[B]a \f[P]\f[I]b\f[P]\f[B] c\f[P]
local function switch(on, off, outer, Text)
   if outer then
      return off .. on .. Text .. off .. outer
   end
   return on .. Text .. off
end

-- styles the escaped text s; font and color are those of the enclosing
-- styles, nil at the top level
local stylize
function stylize(s, font, color)
   local Out = {}
   local Pos = 1
   while true do
      -- the next style of either kind, the first one wins
      local s1, e1 = s:find("!%w%w%b()", Pos)
      local s2, e2 = s:find("#%w+%b()", Pos)
      if s2 and (not s1 or s2 < s1) then s1, e1 = s2, e2 end
      if not s1 then break end
      table.insert(Out, s:sub(Pos, s1 - 1))
      local Style = s:sub(s1, e1)
      local Color, CText = Style:match("^#(%w+)%((.*)%)$")
      local f, FText = Style:match("^!(%w%w)%((.*)%)$")
      if Color then
         local Text = stylize(CText, font, Color)
         table.insert(Out, switch("\\m[" .. Color .. "]", "\\m[]", color and "\\m[" .. color .. "]", Text))
      elseif Fonts[f] then
         local Text = stylize(FText, Fonts[f], color)
         table.insert(Out, switch("\\f[" .. Fonts[f] .. "]", "\\f[P]", font and "\\f[" .. font .. "]", Text))
      elseif StyleFuncs[f] then
         table.insert(Out, StyleFuncs[f](stylize(FText, font, color)))
      else
         table.insert(Out, Style) -- unknown style, stays as it is
      end
      Pos = e1 + 1
   end
   table.insert(Out, s:sub(Pos))
   return table.concat(Out)
end
-- >>>

-- in-text string registers <<<
-- $(XX) is replaced by the groff string XX, only for the names below, any other
-- $(...) stays as it is, so that e.g. "costs $(5)" is not changed
--   DY → document date, see date() and setdate()   (defined by ms)
--   MO → month name                                 (defined by ms)
--   YR → year                                       (defined in Preamble)
--   DW → day of week                                (defined in Preamble)
--   TN → title                                      (defined by title())
--   AN → author names                               (defined by author())
--   PN → page number                                (defined in Preamble)
local Registers = { DY=true, MO=true, YR=true, DW=true, TN=true, AN=true, PN=true }

local function replace(s)
   return (string.gsub(s, '%$%((%u%u)%)', function(name)
      if Registers[name] then return "\\*[" .. name .. "]" end
   end))
end -- >>>

-- full processing of user text: escaping, in-text styling, string registers;
-- color is the color the text is written in, if set by lroff, see setcolor()
local function process(s, color)
   return replace(stylize(escape(s), nil, color))
end

function funcs.raw(t, s) -- <<<
   table.insert(t.Lines, string.format("%s", s))
end -- >>>

function funcs.text(t, s) -- <<<
   table.insert(t.Lines, string.format("\n%s", process(s)))
end -- >>>

function funcs.report(t, suppress) -- <<<
   table.insert(t.Lines, string.format("\n.RP %s\n", suppress and "no" or ""))
end -- >>>

function funcs.title(t, s) -- <<<
   table.insert(t.Lines, string.format('\n.ds TN "%s', (escape(s):gsub("\n", " ")))) -- for $(TN)
   table.insert(t.Lines, string.format("\n.TL\n%s\n", escape(s)))
end -- >>>

function funcs.author(t, s) -- <<<
   t.Authors = t.Authors or {}
   table.insert(t.Authors, (escape(s):gsub("\n", " ")))
   table.insert(t.Lines, string.format('\n.ds AN "%s', table.concat(t.Authors, ", "))) -- for $(AN)
   table.insert(t.Lines, string.format("\n.AU\n%s\n", escape(s)))
end -- >>>

-- function funcs.p1(t) -- <<<
--    table.insert(t.Lines, "\n.P1\n")
-- end -- >>>

function funcs.toc(t, r) -- <<<
   if r then
      table.insert(t.Lines, "\n.TC\n") -- reset to roman numbering
   else
      table.insert(t.Lines, "\n.PX\n")
   end
end -- >>>

function funcs.date(t, s) -- <<<
   if s then
      table.insert(t.Lines, string.format('\n.DA %s\n', quoted(escape(s))))
   else
      table.insert(t.Lines, "\n.DA\n")
   end
end -- >>>

function funcs.setdate(t, s) -- <<<
   if s then
      table.insert(t.Lines, string.format('\n.ND %s\n', quoted(escape(s))))
   else
      table.insert(t.Lines, "\n.ND\n")
   end
   -- insert with \\*(DY
end -- >>>

function funcs.institution(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.AI\n%s\n", escape(s)))
end -- >>>

function funcs.abstract(t, s, suppress) -- <<<
   table.insert(t.Lines, string.format("\n.AB %s\n%s\n.AE\n", suppress and "no" or "", process(s)))
end -- >>>

function funcs.heading(t, s, level) -- <<<
   if t.Config.toc then
      table.insert(t.Lines, string.format("\n.NH %s\n.XN %s\n", level or "", quoted(escape(s))))
   else
      table.insert(t.Lines, string.format("\n.NH %s\n%s\n", level or "", escape(s)))
   end
end -- >>>

-- heading1() to heading9(), so that the level can be chosen without
-- parentheses, e.g. d:heading2 "Text", which is not possible with heading()
for level = 1, 9 do
   funcs["heading" .. level] = function(t, s) return funcs.heading(t, s, level) end
end

function funcs.subheading(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.SH\n%s\n", escape(s)))
end -- >>>

function funcs.paragraph(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.LP\n%s", process(s))) -- no indentation
end -- >>>

function funcs.fparagraph(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.PP\n%s", process(s))) -- first line indentation
end -- >>>

function funcs.hparagraph(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.XP\n%s", process(s))) -- hanging indentation
end -- >>>

function funcs.quote(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.QP\n%s", process(s))) -- quote, left and right indentation
end -- >>>

function funcs.qparagraph(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.QS\n%s\n.QE\n", process(s))) -- quote, left and right indentation, allows further structure
end -- >>>

local function list_helper(t, list, marker, level) -- <<<
   for _,v in ipairs(list) do
      if type(v) == "string" then
         table.insert(t.Lines, string.format("\n.IP %s 2\n%s", marker, process(v)))
      elseif type(v) == "table" then
         table.insert(t.Lines, "\n.RS")
         list_helper(t, v, marker, level+1) 
         table.insert(t.Lines, "\n.RE")
      end
   end
end -- >>>

function funcs.list(t, list, marker) -- <<<
   local level = 2
   local marker = marker or "\\[bu]"
   if type(list) ~= "table" then return end
   list_helper(t, list, marker, level) 
   table.insert(t.Lines, "\n")
end -- >>>

function funcs.blist(t, list) -- <<<
   funcs.list(t, list, "\\[bu]")
end -- >>>

function funcs.hlist(t, list) -- <<<
   funcs.list(t, list, "-")
end -- >>>

local function nlist_helper(t, list, parent, concat) -- <<<
   local marker
   local num = 0
   for i,v in ipairs(list) do
      if type(v) == "string" then
         num = num + 1
         marker = (concat and parent or "") .. tostring(num) .. "."
         table.insert(t.Lines, string.format("\n.IP %s %d\n%s", marker, string.len(marker)+1, process(v)))
      elseif type(v) == "table" then
         table.insert(t.Lines, "\n.RS")
         nlist_helper(t, v, marker or "", concat) 
         table.insert(t.Lines, "\n.RE")
      end
   end
end -- >>>

function funcs.nlist(t, list) -- <<<
   if type(list) ~= "table" then return end
   nlist_helper(t, list, "", false) 
   table.insert(t.Lines, "\n")
end -- >>>

function funcs.Nlist(t, list) -- <<<
   if type(list) ~= "table" then return end
   nlist_helper(t, list, "", true) 
   table.insert(t.Lines, "\n")
end -- >>>

local function flist_helper(t, list, format) -- <<<
   local fmt = format
   local num = 0
   if format == "0" then
      -- pad with zeros to the width of the highest number, only string
      -- entries are numbered, sub lists (tables) are not counted
      local count = 0
      for _,v in ipairs(list) do
         if type(v) == "string" then count = count + 1 end
      end
      fmt = string.rep("0", string.len(tostring(count)))
   end
   for i,v in ipairs(list) do
      if type(v) == "string" then
         num = num + 1
         table.insert(t.Lines, string.format("\n.nr a %d", num))
         table.insert(t.Lines, string.format("\n.af a %s", fmt))
         table.insert(t.Lines, string.format("\n.IP \\na)\n%s", process(v)))
      elseif type(v) == "table" then
         table.insert(t.Lines, "\n.RS")
         flist_helper(t, v, format) 
         table.insert(t.Lines, "\n.RE")
      end
   end
end -- >>>

function funcs.alist(t, list) -- <<<
   if type(list) ~= "table" then return end
   flist_helper(t, list, "a") 
   table.insert(t.Lines, "\n")
end -- >>>

function funcs.Alist(t, list) -- <<<
   if type(list) ~= "table" then return end
   flist_helper(t, list, "A") 
   table.insert(t.Lines, "\n")
end -- >>>

function funcs.rlist(t, list) -- <<<
   if type(list) ~= "table" then return end
   flist_helper(t, list, "i") 
   table.insert(t.Lines, "\n")
end -- >>>

function funcs.Rlist(t, list) -- <<<
   if type(list) ~= "table" then return end
   flist_helper(t, list, "I") 
   table.insert(t.Lines, "\n")
end -- >>>

function funcs.dlist(t, list) -- <<<
   if type(list) ~= "table" then return end
   flist_helper(t, list, "1") 
   table.insert(t.Lines, "\n")
end -- >>>

function funcs.Dlist(t, list) -- <<<
   if type(list) ~= "table" then return end
   flist_helper(t, list, "0") 
   table.insert(t.Lines, "\n")
end -- >>>

function funcs.code(t, s) -- <<<
   -- .nf (no fill) keeps every line as it is, .fi switches filling back on
   -- in code the characters ' ` - ^ ~ must not be replaced by typographic ones (’ ‘ ‐ ˆ ˜)
   local Code = escape(s):gsub("[%'%`%-%^%~]", {
      ["'"] = "\\[aq]", ["`"] = "\\[ga]", ["-"] = "\\-", ["^"] = "\\[ha]", ["~"] = "\\[ti]" })
   table.insert(t.Lines, string.format("\n\n.KS\n.B1\n.SM\n.CW\n.nf\n%s\n.fi\n.NL\n.B2\n.KE\n", Code))
end -- >>>

-- image conversion <<<
-- groff -Tpdf can only embed PDF images, so other formats are converted to PDF

-- file extensions of the images that are converted, and how
local ImageKinds =
{
   eps = "ps", ps = "ps",                                          -- with ghostscript
   png = "raster", jpg = "raster", jpeg = "raster", gif = "raster", -- with one of the
   tif = "raster", tiff = "raster", bmp = "raster", webp = "raster",-- RasterConverters
}

-- programs for raster images, tried in this order until one succeeds; e.g.
-- some Linux distributions forbid ImageMagick to write PDFs, then the next is used
local RasterConverters =
{
   { program = "magick",  call = "magick %s %s"                   }, -- ImageMagick 7
   { program = "convert", call = "convert %s %s"                  }, -- ImageMagick 6
   { program = "gm",      call = "gm convert %s %s"               }, -- GraphicsMagick
   { program = "sips",    call = "sips -s format pdf %s --out %s" }, -- macOS, always installed there
}

local function convert_image(img) -- returns true, or false and an error message
   local From, To = shellquote(img.file), shellquote(img.pdf)
   if img.kind == "ps" then
      if execute(string.format("ps2pdf -dEPSCrop %s %s > /dev/null 2>&1", From, To)) then
         return true
      end
      return false, "lroff error: could not convert image '" .. img.file .. "' to PDF (is ghostscript installed?)\n"
   end
   local Tried = {}
   for _,c in ipairs(RasterConverters) do
      if execute("command -v " .. c.program .. " > /dev/null 2>&1") then
         if execute(string.format(c.call, From, To) .. " > /dev/null 2>&1") then
            return true
         end
         table.insert(Tried, c.program)
      end
   end
   if #Tried == 0 then
      return false, "lroff error: could not convert image '" .. img.file .. "' to PDF, no converter found (install ImageMagick or GraphicsMagick)\n"
   end
   return false, "lroff error: could not convert image '" .. img.file .. "' to PDF, tried " .. table.concat(Tried, ", ") .. " (is it a valid image?)\n"
end
-- >>>

function funcs.image(t, s, cfg) -- <<<
   local Alignment = ""
   local Width
   local Height
   if cfg then
      if cfg.align == "left" then
         Alignment = "-L"
      elseif cfg.align == "right" then
         Alignment = "-R"
      elseif cfg.align == "center" then
         Alignment = "-C"
      elseif cfg.align then
         Alignment = "-I " .. cfg.align
      end
      Width  = cfg.width
      Height = cfg.height
      if Height and not Width then
         -- .PDFPIC takes the height only after a width; the height is a maximum
         -- and the aspect ratio is always kept, so with the line length as
         -- width the height decides the size
         Width = "\\n[.l]u"
      end
   end

   -- groff -Tpdf can only embed PDF images, other formats are converted in
   -- render() (see convert_image()), here the image is only remembered
   local File = tostring(s or "")
   local Ext  = string.lower(string.match(File, "%.(%w+)$") or "")
   local Image = { file = File, kind = ImageKinds[Ext] }
   table.insert(t.Images, Image)
   if Image.kind then
      -- with format "roff" the converted images are kept next to the roff
      -- file, because the roff file refers to them, otherwise they are
      -- temporary files
      local Base = t.Config.tmpfile
      if t.Config.format == "roff" then
         -- .PDFPIC can not handle spaces in file names, so replace them in
         -- the file name part (a directory with spaces is reported by render())
         local Dir, Name = t.Config.output:gsub("%.roff$", ""):match("^(.-)([^/]*)$")
         Base = Dir .. Name:gsub("%s", "_")
      end
      Image.pdf = string.format("%s.img%d.pdf", Base, #t.Images)
   end

   table.insert(t.Lines, string.format("\n.PDFPIC %s %s %s %s\n", Alignment, Image.pdf or File, Width or "", Height or ""))
end -- >>>

function funcs.math(t, s, cfg) -- TODO also test eqn2graph and insert image <<<
   local Alignment = ""
   local Label     = ""
   if cfg then
      if cfg.align == "left" then
         Alignment = "L"
      elseif cfg.align == "right" then
         Alignment = "R"
      elseif cfg.align == "center" then
         Alignment = "C"
      elseif cfg.align then
         Alignment = "I " .. cfg.align
      end
      Label = cfg.label or Label
   end
   table.insert(t.Lines, string.format("\n.EQ %s %s\n%s\n.EN\n", Alignment, Label, s or ""))
end -- >>>

function funcs.table(t, tab, cfg) -- <<<

   if type(tab) ~= "table" then return end

   local ColSep
   local Options
   local Format

   if type(cfg) == "table" then
      if type(cfg.options) == "string" then
         Options = cfg.options .. ";"
      elseif type(cfg.options) == "table" then
         Options = table.concat(cfg.options, " ") .. ";"
      end

      if cfg.format then
         Format = table.concat(cfg.format, "\n") .. "."
      end
   end

   table.insert(t.Lines, string.format("\n.TS"))

   if Options then
      table.insert(t.Lines, string.format("\n%s", Options))
      ColSep = string.match(Options, "tab%((.)%)")
   else
      -- default options; "expand" is not used, because tbl puts the extra width
      -- between the columns, which shifts the text away from the cell borders,
      -- the full width comes from the x column modifier in the default format
      table.insert(t.Lines, "\nallbox;")
   end

   if not ColSep then
      ColSep = "\t"
   end

   if not Format then
      local MaxCol = 0
      for r,row in ipairs(tab) do
         MaxCol = math.max(MaxCol, #row)
      end
      -- x = column gets a share of the full line width, only for the default
      -- options, because tbl does not allow x together with the expand option
      local x = Options and "" or "x"
      -- fR = roman font for the body, otherwise it inherits the current font,
      -- e.g. bold when the table follows a heading directly; the space before
      -- the period keeps tbl from reading "R." as a two letter font name
      Format = string.rep("cb" .. x, MaxCol, " ") .. "\n" .. string.rep("l" .. x .. "fR", MaxCol, " ") .. " ."
   end
   table.insert(t.Lines, string.format("\n%s", Format))

   for r,row in ipairs(tab) do
      local Cells = {}
      for c,cell in ipairs(row) do
         cell = tostring(cell)
         -- keep tbl's special entries as they are: _ = \_ \= \^ \Rx
         if cell:match("^[_=]$") or cell:match("^\\[_=^]$") or cell:match("^\\R.$") then
            Cells[c] = cell
         else
            Cells[c] = process(cell)
         end
      end
      table.insert(t.Lines, string.format("\n%s", table.concat(Cells, ColSep)))
   end

   table.insert(t.Lines, string.format("\n.TE\n"))
end -- >>>

function funcs:newpage(n) -- <<<
   table.insert(self.Lines, string.format("\n.bp %s", n or ""))
end -- >>>

function funcs:defcolor(n, d) -- <<<
   local definition
   if     type(d) == "table"  then -- defcolor("red", {1, 0, 0})
      definition = string.format("%.3f %.3f %.3f", d[1], d[2], d[3])
   elseif type(d) == "string" then -- defcolor("red", "#FF0000")
      definition = d
   end
   table.insert(self.Lines, string.format("\n.defcolor %s rgb %s", n, definition))
end -- >>>

function funcs:setcolor(n, s) -- <<<
   if not n then
      table.insert(self.Lines, "\n.gcolor default\n") -- without argument groff would restore the previous color
      return
   end

   if type(s) == "string" then
      -- .gcolor and the in-text colors share groff's memory of the previous
      -- color, so in-text colors must know that they are inside of n
      table.insert(self.Lines, string.format("\n.gcolor %s\n%s\n.gcolor\n", n, process(s, n)))
   else
      table.insert(self.Lines, string.format("\n.gcolor %s\n", n))
   end
end -- >>>

function funcs:nocolor() -- <<<
   table.insert(self.Lines, "\n.gcolor default\n") -- without argument groff would restore the previous color
end -- >>>

function funcs:setfillcolor(n, s) -- <<<
   if not n then
      table.insert(self.Lines, "\n.fcolor default\n") -- without argument groff would restore the previous color
      return
   end

   if type(s) == "string" then
      table.insert(self.Lines, string.format("\n.fcolor %s\n%s\n.fcolor\n", n, process(s)))
   else
      table.insert(self.Lines, string.format("\n.fcolor %s\n", n))
   end
end -- >>>

function funcs:nofillcolor() -- <<<
   table.insert(self.Lines, "\n.fcolor default\n") -- without argument groff would restore the previous color
end -- >>>

-- rule checks <<<
-- Some functions must be called in a certain order, otherwise groff reports
-- errors (in roff terms) or the layout is silently wrong, e.g. a title in the
-- middle of the text. The checks below report such mistakes as lroff warnings
-- with the file and line of the call; render() returns them with its messages.

local OwnSource = debug.getinfo(1, "S").source

local function caller() -- "file:line" of the first caller outside of lroff.lua
   for level = 3, 50 do
      local info = debug.getinfo(level, "Sl")
      if not info then break end
      if info.source ~= OwnSource then
         return info.short_src .. ":" .. tostring(info.currentline)
      end
   end
   return "?"
end

local function warn(t, message)
   table.insert(t.Warnings, string.format("lroff warning: %s: %s\n", caller(), message))
end

-- functions that put content on the page; the value is the position of the
-- text argument for functions that only output something when a text is given
local Body =
{
   heading=true, subheading=true, paragraph=true, fparagraph=true, hparagraph=true,
   quote=true, qparagraph=true, text=true, code=true, image=true, math=true,
   table=true, list=true, blist=true, hlist=true, nlist=true, Nlist=true,
   alist=true, Alist=true, rlist=true, Rlist=true, dlist=true, Dlist=true,
   roman=true, bold=true, italic=true, bolditalic=true, mono=true,
   underline=true, boxed=true, super=true, sub=true, newpage=true, toc=true,
   larger=1, smaller=1, setcolor=2, setfillcolor=2,
}
for level = 1, 9 do Body["heading" .. level] = true end

local function before_text(t, name)
   if t.State.body then
      warn(t, string.format("%s() must be called before any text, but %s() was called before", name, t.State.body))
   end
end

local Checks = {}

function Checks.report(t)
   local s = t.State.seen
   if s.title or s.author or s.institution or s.abstract or t.State.body then
      warn(t, "report() must be called first, before title(), author(), institution(), abstract() and any text")
   end
end

function Checks.title(t)
   if t.State.seen.title then warn(t, "title() can only be called once") end
   before_text(t, "title")
end

function Checks.author(t)
   if not t.State.seen.title then warn(t, "author() needs title() before it") end
   before_text(t, "author")
end

function Checks.institution(t)
   if not t.State.seen.author then warn(t, "institution() needs author() before it") end
   before_text(t, "institution")
end

function Checks.abstract(t)
   if not t.State.seen.title then warn(t, "abstract() needs title() before it") end
   if t.State.seen.abstract then warn(t, "abstract() can only be called once") end
   before_text(t, "abstract")
end

-- checks that can only be done at the end, called by render()
local function final_checks(t)
   local Warnings = {}
   if t.State.seen.report and not t.State.seen.title then
      table.insert(Warnings, "lroff warning: report() needs a title()\n")
   end
   return table.concat(Warnings)
end

-- wrap the functions with the checks; lroff functions call each other, e.g.
-- blist() calls list(), so only the outermost call is checked and recorded
local function wrap(name, f)
   return function(t, ...)
      local State = t.State
      if State.depth == 0 then
         if Checks[name] then Checks[name](t, ...) end
         local b = Body[name]
         if not State.body and (b == true or (b and select(b, ...) ~= nil)) then
            State.body = name
         end
         State.seen[name] = true
      end
      State.depth = State.depth + 1
      local r1, r2 = f(t, ...)
      State.depth = State.depth - 1
      return r1, r2
   end
end

for name in pairs(Checks) do funcs[name] = wrap(name, funcs[name]) end
for name in pairs(Body)   do funcs[name] = wrap(name, funcs[name]) end
-- >>>

-- groff preprocessors and the macro that starts their part of the document;
-- only the needed ones are used, grap and chem produce pic code, groff then
-- runs pic automatically
local Preprocessors =
{
   { flag = "-e", macro = "EQ"     }, -- eqn:  math, math()
   { flag = "-t", macro = "TS"     }, -- tbl:  tables, table()
   { flag = "-p", macro = "PS"     }, -- pic:  drawings
   { flag = "-G", macro = "G1"     }, -- grap: graphs
   { flag = "-j", macro = "cstart" }, -- chem: chemical formulas
}

-- the groff command for a document: program, detected options, paper size,
-- options from the config; user text can not start a line with a macro,
-- because escape() puts \& in front of a leading dot, so only lroff's own
-- macros and raw() text are found
local function groff_command(t, Roff)
   local Cfg   = t.Config
   local Flags = { shellquote(Cfg.groff), "-Tpdf" }
   if #t.Images > 0 then
      table.insert(Flags, "-U") -- unsafe mode, .PDFPIC calls pdfinfo to get the image size
   end
   table.insert(Flags, "-ms")
   local Text = "\n" .. Roff
   for _,p in ipairs(Preprocessors) do
      if Text:find("\n[.']" .. p.macro .. "%f[^%w]") then
         table.insert(Flags, p.flag)
      end
   end
   if Cfg.paper then -- e.g. "a4": -d for the page size in groff, -P for the PDF page
      table.insert(Flags, shellquote("-dpaper=" .. Cfg.paper))
      table.insert(Flags, shellquote("-P-p" .. Cfg.paper))
   end
   if type(Cfg.groffoptions) == "table" then -- each entry one option, quoted for the shell
      for _,o in ipairs(Cfg.groffoptions) do table.insert(Flags, shellquote(o)) end
   elseif Cfg.groffoptions then              -- a string is passed to the shell as it is
      table.insert(Flags, tostring(Cfg.groffoptions))
   end
   return table.concat(Flags, " ")
end

function funcs.render(t) -- <<<

   local Format = t.Config.format
   local TmpFiles = {}  -- deleted at the end, unless the config option keep is true
   local function finish(ok, message)
      if not t.Config.keep then
         for _,f in ipairs(TmpFiles) do os.remove(f) end
      end
      -- lroff warnings first, they explain groff errors that may follow
      return ok, table.concat(t.Warnings) .. final_checks(t) .. message
   end

   if Format ~= "pdf" and Format ~= "roff" then
      return finish(false, "lroff error: unknown format '" .. tostring(Format) .. "', use \"pdf\" or \"roff\"\n")
   end

   -- check and convert the images
   for _,img in ipairs(t.Images) do
      if (img.pdf or img.file):find("%s") then
         return finish(false, "lroff error: image path '" .. (img.pdf or img.file) .. "' contains spaces, which groff's .PDFPIC does not support\n")
      end
      local h = io.open(img.file, "r")
      if not h then
         return finish(false, "lroff error: image file '" .. img.file .. "' not found\n")
      end
      h:close()
      if img.pdf then
         if Format == "pdf" then table.insert(TmpFiles, img.pdf) end
         local ok, message = convert_image(img)
         if not ok then return finish(false, message) end
      end
   end

   -- the roff document; an empty line at the start would count as text and
   -- start the first page, then macros like .RP that must come first would fail
   local Roff = table.concat(t.Lines):gsub("^\n+", "")
   if t.Config.toc then -- added here only, so that render() can be called more than once
      Roff = Roff .. "\n.TC\n"
   end
   local Groff = groff_command(t, Roff)

   -- format "roff": write the roff file as output, groff is not called; the
   -- first line is a comment with the command that creates the PDF
   if Format == "roff" then
      local Out_h, err = io.open(t.Config.output, "w")
      if not Out_h then
         return finish(false, "lroff error: could not write output file '" .. t.Config.output .. "': " .. tostring(err) .. "\n")
      end
      local Pdf = t.Config.output:gsub("%.roff$", "") .. ".pdf"
      Out_h:write(string.format('.\\" created by lroff, create the PDF with: %s %s > %s\n',
         Groff, shellquote(t.Config.output), shellquote(Pdf)))
      Out_h:write(Roff)
      Out_h:close()
      return finish(true, "")
   end

   -- format "pdf": write the roff file as temporary file
   local TmpFile_h, err = io.open(t.Config.tmpfile, "w")
   if not TmpFile_h then
      return finish(false, "lroff error: could not open lroff temporary file '" .. t.Config.tmpfile .. "' for writing: " .. tostring(err) .. "\n")
   end
   table.insert(TmpFiles, t.Config.tmpfile)
   TmpFile_h:write(Roff)
   TmpFile_h:close()

   -- run groff, the PDF is first written to a temporary file, so that a
   -- failing run does not destroy an existing output file
   local ErrFile = t.Config.tmpfile .. ".err"
   local PdfFile = t.Config.tmpfile .. ".pdf"
   table.insert(TmpFiles, ErrFile)
   table.insert(TmpFiles, PdfFile)
   local Call = string.format("{ %s %s > %s; } 2> %s",
      Groff, shellquote(t.Config.tmpfile), shellquote(PdfFile), shellquote(ErrFile))
   local ok = execute(Call)
   local Messages = readfile(ErrFile)

   if not ok then
      return finish(false, "lroff error: groff failed:\n" .. Messages)
   end

   -- copy the PDF to the output file
   local Pdf = readfile(PdfFile, "rb")
   local Out_h, err = io.open(t.Config.output, "wb")
   if not Out_h then
      return finish(false, "lroff error: could not write output file '" .. t.Config.output .. "': " .. tostring(err) .. "\n")
   end
   Out_h:write(Pdf)
   Out_h:close()

   return finish(true, Messages) -- Messages may contain groff warnings
end -- >>>

-- header and footer <<<
-- ms prints the strings LH, CH, RH at the top of every page (except page 1,
-- unless .P1 is used) and LF, CF, RF at the bottom; they are set at the start
-- of the document by new(), because .P1 only works before any text
local PageStrings =
{
   header = { left = "LH", center = "CH", right = "RH" },
   footer = { left = "LF", center = "CF", right = "RF" },
}

local function page_strings(t)
   if t.Config.firstpageheader then
      table.insert(t.Lines, "\n.P1")
   end
   for _,which in ipairs{ "header", "footer" } do
      local Parts = t.Config[which]
      if type(Parts) == "table" then
         for _,pos in ipairs{ "left", "center", "right" } do
            if Parts[pos] ~= nil then
               -- the backslashes are doubled, so that the escapes are
               -- interpreted when the header is printed, not when the string
               -- is defined, e.g. $(PN) must give the page number of each page
               local Text = process(tostring(Parts[pos])):gsub("\n", " "):gsub("\\", "\\\\")
               table.insert(t.Lines, string.format('\n.ds %s "%s', PageStrings[which][pos], Text))
            end
         end
      end
   end
end
-- >>>

function lroff.new(cfg) -- <<<

   local Cfg = cfg or {}
   local Doc = { Lines={}, Config={} }

   Doc.Config.format  = Cfg.format  or "pdf"
   Doc.Config.output  = Cfg.output  or "output." .. Doc.Config.format
   Doc.Config.tmpfile = Cfg.tmpfile or tmpname()
   Doc.Config.toc     = Cfg.toc     or false
   Doc.Config.keep    = Cfg.keep    or false -- keep temporary files, e.g. to look at the roff file
   Doc.Config.groff   = Cfg.groff   or "groff" -- groff program
   Doc.Config.paper   = Cfg.paper              -- paper size, e.g. "a4", default is groff's (letter)
   Doc.Config.groffoptions = Cfg.groffoptions  -- extra groff options, table or string
   Doc.Config.header  = Cfg.header             -- { left=, center=, right= }, see page_strings()
   Doc.Config.footer  = Cfg.footer             -- the same for the footer
   Doc.Config.firstpageheader = Cfg.firstpageheader or false -- header also on page 1

   Doc.Images   = {}
   Doc.Warnings = {}                           -- lroff warnings from the rule checks
   Doc.State    = { seen = {}, depth = 0 }     -- for the rule checks

   Doc.__index = funcs

   setmetatable(Doc, Doc)

   for i,v in pairs(color) do
      table.insert(Doc.Lines, string.format("\n.defcolor %s rgb %s", i, v))
   end
   table.insert(Doc.Lines, "\n" .. (Preamble:gsub("\n$", ""))) -- no empty line, it would start the first page
   page_strings(Doc)

   return Doc
end -- >>>

return lroff

--  vim: fdm=marker fmr=<<<,>>>
