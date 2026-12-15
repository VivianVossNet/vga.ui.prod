-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's text (K1121): one line or block of words in one of LibVGA's faces - a font string made on a frame, its kind one of VGA.Face's, its colour one of LibVGA's or the face's own. Its plan: kind, colour, across (LEFT, CENTER, RIGHT), width, words, shown, lines, and spacing, the room between its lines where it breaks onto several - the bold objective on the quest's parchment (K1410); update changes what the plan names and nothing else. A name is set in capitals with the letters a language adds to the plain ones (read_capitals, K0837). A text's width and height are read plainly where the game gives them, and where it gives a secret value - on regions laid in an item tooltip - measured again on a hidden font string on UIParent with the same font and words (read_width, read_height, K0758); a sample's width or height in a given font on a second hidden one (read_sample_width, K0817; read_sample_height, K0781) - two, since a font string once given its font by SetFont keeps being given it so (R5.3, K1123); where even the hidden one gives a secret value the width is 0 and the height one line of the font's size, never a secret value, so no layout adding it up breaks (K0817, K0845).

-- {K1410} {K1198} {K1138} {K1136} {K1123} {K1121} {K0845} {K0837} {K0817} {K0781} {K0758}

local VGA = LibVGA
VGA.Text = {}
local CAPITALS = { ["à"] = "À", ["á"] = "Á", ["â"] = "Â", ["ã"] = "Ã", ["ä"] = "Ä", ["å"] = "Å", ["æ"] = "Æ", ["ç"] = "Ç", ["è"] = "È", ["é"] = "É", ["ê"] = "Ê", ["ë"] = "Ë", ["ì"] = "Ì", ["í"] = "Í", ["î"] = "Î", ["ï"] = "Ï", ["ð"] = "Ð", ["ñ"] = "Ñ", ["ò"] = "Ò", ["ó"] = "Ó", ["ô"] = "Ô", ["õ"] = "Õ", ["ö"] = "Ö", ["ø"] = "Ø", ["ù"] = "Ù", ["ú"] = "Ú", ["û"] = "Û", ["ü"] = "Ü", ["ý"] = "Ý", ["þ"] = "Þ", ["а"] = "А", ["б"] = "Б", ["в"] = "В", ["г"] = "Г", ["д"] = "Д", ["е"] = "Е", ["ж"] = "Ж", ["з"] = "З", ["и"] = "И", ["й"] = "Й", ["к"] = "К", ["л"] = "Л", ["м"] = "М", ["н"] = "Н", ["о"] = "О", ["п"] = "П", ["р"] = "Р", ["с"] = "С", ["т"] = "Т", ["у"] = "У", ["ф"] = "Ф", ["х"] = "Х", ["ц"] = "Ц", ["ч"] = "Ч", ["ш"] = "Ш", ["щ"] = "Щ", ["ъ"] = "Ъ", ["ы"] = "Ы", ["ь"] = "Ь", ["э"] = "Э", ["ю"] = "Ю", ["я"] = "Я", ["ё"] = "Ё" }

local function update_kind(text, kind)
    text:SetFontObject(VGA.Face.read_font(kind))
end

local function update_colour(text, colour)
    text:SetTextColor(unpack(colour))
end

local function update_across(text, across)
    text:SetJustifyH(across)
end

local function update_width(text, width)
    text:SetWidth(width)
end

local function update_words(text, words)
    text:SetText(words)
end

local function update_shown(text, shown)
    text:SetShown(shown)
end

local function update_spacing(text, spacing)
    text:SetSpacing(spacing)
end

local function update_lines(text, lines)
    text:SetWordWrap(lines > 1)
    text:SetMaxLines(lines)
end

VGA.Text.PLAN = {
    { "kind", "string", update_kind },
    { "colour", "colour", update_colour },
    { "across", "LEFT|CENTER|RIGHT", update_across },
    { "width", "number", update_width },
    { "words", "string", update_words },
    { "shown", "boolean", update_shown },
    { "lines", "number", update_lines },
    { "spacing", "number", update_spacing },
}

function VGA.Text.create(parent, plan)
    local text = parent:CreateFontString(nil, "OVERLAY")
    VGA.Plan.update(text, plan, VGA.Text.PLAN)
    return text
end

function VGA.Text.update(text, plan)
    VGA.Plan.update(text, plan, VGA.Text.PLAN)
end

function VGA.Text.read_capitals(name)
    local upper = name:upper()
    for small, capital in pairs(CAPITALS) do upper = upper:gsub(small, capital) end
    return upper
end

local probes = {}

local function read_probe(key)
    if not probes[key] then
        probes[key] = UIParent:CreateFontString(nil, "OVERLAY")
        probes[key]:Hide()
    end
    return probes[key]
end

local function read_copy(text)
    local probe = read_probe("copy")
    local face, size, flags = text:GetFont()
    if face then probe:SetFont(face, size, flags or "") end
    probe:SetText(text:GetText() or "")
    return probe
end

local function read_sample(font, words)
    local probe = read_probe("sample")
    probe:SetFontObject(font)
    probe:SetText(words)
    return probe
end

local function check_plain(value)
    return not (issecretvalue and issecretvalue(value))
end

local function read_plain_measure(value)
    if check_plain(value) then return value or 0 end
    return 0
end

local function read_font_line(region)
    local _, size = region:GetFont()
    if type(size) == "number" and check_plain(size) then return size end
    return 0
end

function VGA.Text.read_width(text)
    local width = text:GetStringWidth()
    if check_plain(width) then return width end
    return read_plain_measure(read_copy(text):GetStringWidth())
end

function VGA.Text.read_height(text)
    local height = text:GetStringHeight()
    if check_plain(height) then return height end
    local measured = read_copy(text):GetStringHeight()
    if check_plain(measured) then return measured or 0 end
    return read_font_line(text)
end

function VGA.Text.read_sample_width(font, words)
    return read_plain_measure(read_sample(font, words):GetStringWidth())
end

function VGA.Text.read_sample_height(font, words)
    local probe = read_sample(font, words)
    local height = probe:GetStringHeight()
    if check_plain(height) then return height or 0 end
    return read_font_line(probe)
end
