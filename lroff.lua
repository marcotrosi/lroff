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

local function readfile(path) -- return file content or empty string
   local h = io.open(path, "r")
   if not h then return "" end
   local content = h:read("*a")
   h:close()
   return content
end
-- >>>

function funcs.roman(t, s, post, pre) -- <<<
   table.insert(t.Lines, string.format("\n.R %q %q %q", s or "", post or "", pre or ""))
end -- >>>

function funcs.bold(t, s, post, pre) -- <<<
   table.insert(t.Lines, string.format("\n.B %q %q %q", s or "", post or "", pre or ""))
end -- >>>

function funcs.italic(t, s, post, pre) -- <<<
   table.insert(t.Lines, string.format("\n.I %q %q %q", s or "", post or "", pre or ""))
end -- >>>

function funcs.bolditalic(t, s, post, pre) -- <<<
   table.insert(t.Lines, string.format("\n.BI %q %q %q", s or "", post or "", pre or ""))
end -- >>>

function funcs.mono(t, s, post, pre) -- <<<
   table.insert(t.Lines, string.format("\n.CW %q %q %q", s or "", post or "", pre or ""))
   -- .ds FAM C  for Courier
   -- .ds FAM T  for Times
   -- TODO see manual
end -- >>>

function funcs.underline(t, s, post) -- <<<
   table.insert(t.Lines, string.format("\n.UL %q %q", s or "", post or ""))
end -- >>>

function funcs.boxed(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.BX %q", s or ""))
end -- >>>

function funcs.larger(t, s, times) -- <<<
   if s then
      table.insert(t.Lines, string.format("\n%s%s\n.NL\n", string.rep(".LG\n", times or 1), s))
   else
      table.insert(t.Lines, string.format("\n%s", string.rep(".LG\n", times or 1)))
   end
end -- >>>

function funcs.smaller(t, s, times) -- <<<
   if s then
      table.insert(t.Lines, string.format("\n%s%s\n.NL\n", string.rep(".SM\n", times or 1), s))
   else
      table.insert(t.Lines, string.format("\n%s", string.rep(".SM\n", times or 1)))
   end
end -- >>>

function funcs.normal(t) -- <<<
   table.insert(t.Lines, "\n.NL")
end -- >>>

function funcs.super(t, s) -- <<<
   table.insert(t.Lines, string.format('\\*{%s\\*}', s))
end -- >>>

function funcs.sub(t, s) -- <<<
   table.insert(t.Lines, string.format('\\*<%s\\*>', s))
end -- >>>

-- in-text formatting <<<
local StyleFuncs =
{
   ['bo'] = function(s) return string.format("\n.B %q\n", s) end,
   ['it'] = function(s) return string.format("\n.I %q\n", s) end,
   ['bi'] = function(s) return string.format("\n.BI %q\n", s) end,
   ['mo'] = function(s) return string.format("\n.CW %q\n", s) end,
   ['ul'] = function(s) return string.format("\n.UL %q\n", s) end,
   ['bx'] = function(s) return string.format("\n.BX %q\n", s) end,
   ['sp'] = function(s) return string.format('\\*{%s\\*}', s) end,
   ['sb'] = function(s) return string.format('\\*<%s\\*>', s) end,
   ['l1'] = function(s) return string.format("\n.LG\n%s\n.NL\n", s) end,
   ['l2'] = function(s) return string.format("\n.LG\n.LG\n%s\n.NL\n", s) end,
   ['l3'] = function(s) return string.format("\n.LG\n.LG\n.LG\n%s\n.NL\n", s) end,
   ['s1'] = function(s) return string.format("\n.SM\n%s\n.NL\n", s) end,
   ['s2'] = function(s) return string.format("\n.SM\n.SM\n%s\n.NL\n", s) end,
   ['s3'] = function(s) return string.format("\n.SM\n.SM\n.SM\n%s\n.NL\n", s) end,
}

function stylize(s)
   local S = string.gsub(s, '(%s*)(!%w%w%b())(%s*)',
   function(a,b,c)
      local f = b:sub(2,3)                     --!bo(xx) -> 5,-2 get xx
      return StyleFuncs[f] and StyleFuncs[f](b:sub(5,-2)) or a..b..c
   end)
   S = string.gsub(S, '(%s*)(#%w+%b())(%s*)',
   function(a,b,c)
      local Color, Text = string.match(b, '^#(%w+)%((.*)%)$')
      return string.format([[%s\m[%s]%s\m[]%s]], a, Color, Text, c)
   end)
   return S
end
-- >>>

-- in-text string registers <<<
function replace(s)
-- DY → document date
-- MO → month
-- YR → year
-- DW → day of week
-- TN → title name
-- AN → author name               -- $(xx) -> 3,-2 get xx
   local S = string.gsub(s, '(%s*)($%b())(%s*)',
   function(a,b,c)
      return a.."\\*["..b:sub(3,4).."]"..c
   end)
   return S
end -- >>>

function funcs.raw(t, s) -- <<<
   table.insert(t.Lines, string.format("%s", s))
end -- >>>

function funcs.text(t, s) -- <<<
   table.insert(t.Lines, string.format("\n%s", replace(stylize(s))))
end -- >>>

function funcs.report(t, suppress) -- <<<
   table.insert(t.Lines, string.format(".RP %s\n", suppress and "no" or ""))
end -- >>>

function funcs.title(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.TL\n%s\n", s))
end -- >>>

function funcs.author(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.AU\n%s\n", s))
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
      table.insert(t.Lines, string.format('\n.DA "%s"\n', s))
   else
      table.insert(t.Lines, "\n.DA\n")
   end
end -- >>>

function funcs.setdate(t, s) -- <<<
   if s then
      table.insert(t.Lines, string.format('\n.ND "%s"\n', s))
   else
      table.insert(t.Lines, "\n.ND\n")
   end
   -- insert with \\*(DY
end -- >>>

function funcs.institution(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.AI\n%s\n", s))
end -- >>>

function funcs.abstract(t, s, suppress) -- <<<
   table.insert(t.Lines, string.format("\n.AB %s\n%s\n.AE\n", suppress and "no" or "", replace(stylize(s))))
end -- >>>

function funcs.heading(t, s, level) -- <<<
   if t.Config.toc then
      table.insert(t.Lines, string.format("\n.NH %s\n.XN %s\n", level and level or "", s))
   else
      table.insert(t.Lines, string.format("\n.NH %s\n%s\n", level and level or "", s))
   end
end

-- heading functions for each level for convenience <<<
function funcs.heading1(t, s) -- <<<
   if t.Config.toc then
      table.insert(t.Lines, string.format("\n.NH 1\n.XN %s\n", s))
   else
      table.insert(t.Lines, string.format("\n.NH 1\n%s\n", s))
   end
end -- >>>
function funcs.heading2(t, s) -- <<<
   if t.Config.toc then
      table.insert(t.Lines, string.format("\n.NH 2\n.XN %s\n", s))
   else
      table.insert(t.Lines, string.format("\n.NH 2\n%s\n", s))
   end
end -- >>>
function funcs.heading3(t, s) -- <<<
   if t.Config.toc then
      table.insert(t.Lines, string.format("\n.NH 3\n.XN %s\n", s))
   else
      table.insert(t.Lines, string.format("\n.NH 3\n%s\n", s))
   end
end -- >>>
function funcs.heading4(t, s) -- <<<
   if t.Config.toc then
      table.insert(t.Lines, string.format("\n.NH 4\n.XN %s\n", s))
   else
      table.insert(t.Lines, string.format("\n.NH 4\n%s\n", s))
   end
end -- >>>
function funcs.heading5(t, s) -- <<<
   if t.Config.toc then
      table.insert(t.Lines, string.format("\n.NH 5\n.XN %s\n", s))
   else
      table.insert(t.Lines, string.format("\n.NH 5\n%s\n", s))
   end
end -- >>>
function funcs.heading6(t, s) -- <<<
   if t.Config.toc then
      table.insert(t.Lines, string.format("\n.NH 6\n.XN %s\n", s))
   else
      table.insert(t.Lines, string.format("\n.NH 6\n%s\n", s))
   end
end -- >>>
function funcs.heading7(t, s) -- <<<
   if t.Config.toc then
      table.insert(t.Lines, string.format("\n.NH 7\n.XN %s\n", s))
   else
      table.insert(t.Lines, string.format("\n.NH 7\n%s\n", s))
   end
end -- >>>
function funcs.heading8(t, s) -- <<<
   if t.Config.toc then
      table.insert(t.Lines, string.format("\n.NH 8\n.XN %s\n", s))
   else
      table.insert(t.Lines, string.format("\n.NH 8\n%s\n", s))
   end
end -- >>>
function funcs.heading9(t, s) -- <<<
   if t.Config.toc then
      table.insert(t.Lines, string.format("\n.NH 9\n.XN %s\n", s))
   else
      table.insert(t.Lines, string.format("\n.NH 9\n%s\n", s))
   end
end -- >>>
-- >>>
-- >>>

function funcs.subheading(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.SH\n%s\n", s))
end -- >>>

function funcs.paragraph(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.LP\n%s", replace(stylize(s)) or "")) -- no indentation
end -- >>>

function funcs.fparagraph(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.PP\n%s", replace(stylize(s)) or "")) -- first line indentation
end -- >>>

function funcs.hparagraph(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.XP\n%s", replace(stylize(s)) or "")) -- hanging indentation
end -- >>>

function funcs.quote(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.QP\n%s", replace(stylize(s)) or "")) -- quote, left and right indentation
end -- >>>

function funcs.qparagraph(t, s) -- <<<
   table.insert(t.Lines, string.format("\n.QS\n%s\n.QE\n", replace(stylize(s)) or "")) -- quote, left and right indentation, allows further structure
end -- >>>

function list_helper(t, list, marker, level) -- <<<
   for _,v in ipairs(list) do
      if type(v) == "string" then
         table.insert(t.Lines, string.format("\n.IP %s 2\n%s", marker, v))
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

function nlist_helper(t, list, parent, concat) -- <<<
   local marker
   local num = 0
   for i,v in ipairs(list) do
      if type(v) == "string" then
         num = num + 1
         marker = (concat and parent or "") .. tostring(num) .. "."
         table.insert(t.Lines, string.format("\n.IP %s %d\n%s", marker, string.len(marker)+1, v))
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

function flist_helper(t, list, format) -- <<<
   local fmt = format
   local num = 0
   if format == "0" then
      -- TODO if I want to improve then I should not use #list but only count
      --      the number of string entries, means excluding the table entries
      fmt = string.rep("0", string.len(tostring(#list)))
   end
   for i,v in ipairs(list) do
      if type(v) == "string" then
         num = num + 1
         table.insert(t.Lines, string.format("\n.nr a %d", num))
         table.insert(t.Lines, string.format("\n.af a %s", fmt))
         table.insert(t.Lines, string.format("\n.IP \\na)\n%s", v))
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
   table.insert(t.Lines, string.format("\n\n.KS\n.B1\n.SM\n.CW\n%s\n.NL\n.B2\n.KE\n", s or ""))
end -- >>>

function funcs.image(t, s, cfg) -- TODO automatic conversion on non-eps files using imagemagick <<<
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
      Width  = cfg.width  or ""
      if cfg.width then -- height can only be given if the width is given TODO check if it works by spaces cause with math it works too
         Height = cfg.height or ""
      end
   end

   -- groff -Tpdf can only embed PDF images, so convert EPS/PS files with ghostscript
   local File = s or ""
   local Ext  = string.lower(string.match(File, "%.(%w+)$") or "")
   if Ext == "eps" or Ext == "ps" then
      t.ImageCount = (t.ImageCount or 0) + 1
      local PdfFile = string.format("%s.img%d.pdf", t.Config.tmpfile, t.ImageCount)
      local h = io.open(File, "r")
      if not h then
         return false, "lroff error: image file '" .. File .. "' not found\n"
      end
      h:close()
      local Call = string.format("ps2pdf -dEPSCrop %s %s > /dev/null 2>&1", shellquote(File), shellquote(PdfFile))
      if not execute(Call) then
         return false, "lroff error: could not convert image '" .. File .. "' to PDF (is ghostscript installed?)\n"
      end
      File = PdfFile
   end

   table.insert(t.Lines, string.format("\n.PDFPIC %s %s %s %s\n", Alignment, File, Width or "", Height or ""))
   return true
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
      table.insert(t.Lines, "\nallbox expand;") -- default options
   end

   if not ColSep then
      ColSep = "\t"
   end

   if not Format then
      local MaxCol = 0
      for r,row in ipairs(tab) do
         MaxCol = math.max(MaxCol, #row)
      end
      Format = string.rep("cb", MaxCol, " ") .. "\n" .. string.rep("l", MaxCol, " ") .. "."
   end
   table.insert(t.Lines, string.format("\n%s", Format))

   for r,row in ipairs(tab) do
      table.insert(t.Lines, string.format("\n%s", table.concat(row, ColSep)))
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
      table.insert(self.Lines, "\n.gcolor\n")
      return
   end

   if type(s) == "string" then
      table.insert(self.Lines, string.format("\n.gcolor %s\n%s\n.gcolor\n", n, s ))
   else
      table.insert(self.Lines, string.format("\n.gcolor %s\n", n))
   end
end -- >>>

function funcs:nocolor() -- <<<
   table.insert(self.Lines, "\n.gcolor\n")
end -- >>>

function funcs:setfillcolor(n, s) -- <<<
   if not n then
      table.insert(self.Lines, "\n.fcolor\n")
      return
   end

   if type(s) == "string" then
      table.insert(self.Lines, string.format("\n.fcolor %s\n%s\n.gcolor\n", n, s ))
   else
      table.insert(self.Lines, string.format("\n.fcolor %s\n", n))
   end
end -- >>>

function funcs:nofillcolor() -- <<<
   table.insert(self.Lines, "\n.fcolor\n")
end -- >>>

function funcs.render(t) -- <<<

   if t.Config.toc then
      table.insert(t.Lines, "\n.TC\n")
   end

   local TmpFile_h, err = io.open(t.Config.tmpfile, "w")

   if not TmpFile_h then
      return false, "lroff error: could not open lroff temporary file '" .. t.Config.tmpfile .. "' for writing: " .. tostring(err) .. "\n"
   end

   for _,l in ipairs(t.Lines) do
      TmpFile_h:write(l)
   end
   TmpFile_h:close()

   -- -U (unsafe mode) is needed by .PDFPIC, which calls pdfinfo to get the image size
   -- TODO check if it makes more sense to add -e -t -p -G only when eqn, tbl, pic and grap are really needed
   local ErrFile = t.Config.tmpfile .. ".err"
   local Call = string.format("{ groff -Tpdf -U -ms -e -t -p -G %s > %s; } 2> %s",
      shellquote(t.Config.tmpfile), shellquote(t.Config.output), shellquote(ErrFile))
   local ok = execute(Call)
   local Messages = readfile(ErrFile)
   os.remove(ErrFile)

   if not ok then
      return false, "lroff error: groff failed:\n" .. Messages
   end
   return true, Messages -- Messages may contain groff warnings
end -- >>>

function lroff.new(cfg) -- <<<

   local Cfg = cfg or {}
   local Doc = { Lines={}, Config={} }

   Doc.Config.format  = Cfg.format  or "pdf"
   Doc.Config.output  = Cfg.output  or "output." .. Doc.Config.format
   Doc.Config.tmpfile = Cfg.tmpfile or "/tmp/l.roff" -- TODO ??? should I use os.getenv('TMP') ???
   Doc.Config.toc     = Cfg.toc     or false

   Doc.__index = funcs

   setmetatable(Doc, Doc)

   for i,v in pairs(color) do
      table.insert(Doc.Lines, string.format("\n.defcolor %s rgb %s", i, v))
   end

   return Doc
end -- >>>

return lroff

--  vim: fdm=marker fmr=<<<,>>>
