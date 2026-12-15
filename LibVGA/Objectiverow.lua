-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's objective row (K1410), a meta-object as the quest tracker drew its objectives (manual/view/vga-probe.html .qw, K0548): a small bead in the colour its owner gives - the game's colour of the quest's difficulty -, a white light at its upper left and a faint shade at its lower right laid over it, centred in a column of twelve draft pixels on the middle of the first line; the words in the column after it, six draft pixels on, broken at their words onto further lines, a pixel between them; the count at the right of the first line, eight draft pixels after the words; under an open one, five draft pixels down, a thin bar of three filled in gold to the share done; a done one in the quieter ink without its bar, each line struck through as long as its words. Used by the quest tracker (Quests.lua) and by the card »Nächster Schritt« of the window »Questlog« (Questlog.lua); placed by its owner, which reads its height (VGA.ObjectiveRow.read_height); its words are measured on one hidden font string for all rows (VGA.ObjectiveRow.read_measure). One task: show one objective of a quest.

-- {K1410} {K0548}

local VGA = LibVGA
VGA.ObjectiveRow = {}
local colours = VGA.COLOURS
local INK = { 0.788, 0.773, 0.737 }
local DONE = { 0.435, 0.424, 0.4 }
local TRACK = { 0.165, 0.177, 0.2 }
local SPACING = 1
local COLUMN, GAP, COUNT_GAP, DOT, BAR, BAR_GAP = 12, 6, 8, 5, 3, 5
local measure

VGA.ObjectiveRow.PLAN = {
    { "words", "string" },
    { "have", "number" },
    { "need", "number" },
    { "done", "boolean" },
    { "colour", "colour" },
    { "font", "any" },
    { "width", "number" },
}

function VGA.ObjectiveRow.create(parent)
    local row = CreateFrame("Frame", nil, parent)
    row.grid = VGA.Grid.create(row, { columns = { COLUMN, "rest", "auto" }, gaps = { GAP, COUNT_GAP }, row = 0, x = { "left", "left", "right" }, y = "top", fill = { [2] = true } })
    row.text = VGA.Text.create(row, { kind = "body", colour = INK })
    row.text:SetJustifyH("LEFT")
    row.text:SetWordWrap(true)
    row.text:SetSpacing(SPACING)
    row.count = VGA.Text.create(row, { kind = "figures_body", colour = INK })
    row.dot = VGA.Bead.create(row, { layer = "ARTWORK", level = 0 })
    row.strikes = {}
    row.bar = CreateFrame("Frame", nil, row)
    row.bar.track = VGA.Surface.create(row.bar, { layer = "ARTWORK", level = 0 })
    row.bar.fill = CreateFrame("Frame", nil, row.bar)
    row.bar.fill.surface = VGA.Surface.create(row.bar.fill, { layer = "ARTWORK", level = 1 })
    return row
end

function VGA.ObjectiveRow.read_measure()
    if not measure then
        measure = VGA.Text.create(UIParent, { kind = "body" })
        measure:Hide()
    end
    return measure
end

local function read_width(row, words)
    local probe = VGA.ObjectiveRow.read_measure()
    probe:SetFontObject(row.font)
    probe:SetText(words or "")
    if probe.GetUnboundedStringWidth then return probe:GetUnboundedStringWidth() end
    return probe:GetStringWidth()
end

local function read_lines(row, words, room)
    local lines, line = {}, ""
    for word in (words or ""):gmatch("%S+") do
        local tried = line == "" and word or line .. " " .. word
        if line ~= "" and read_width(row, tried) > room then
            lines[#lines + 1], line = line, word
        else
            line = tried
        end
    end
    lines[#lines + 1] = line
    return lines
end

local function update_strikes(row, lines, line, shown)
    for index, words in ipairs(lines) do
        local strike = row.strikes[index] or row:CreateTexture(nil, "OVERLAY")
        strike:SetColorTexture(DONE[1], DONE[2], DONE[3], 1)
        strike:ClearAllPoints()
        strike:SetPoint("LEFT", row.text, "TOPLEFT", 0, -((index - 1) * (line + SPACING) + line / 2))
        strike:SetSize(math.max(1, read_width(row, words)), 1)
        strike:SetShown(shown)
        row.strikes[index] = strike
    end
    for index = #lines + 1, #row.strikes do row.strikes[index]:Hide() end
end

local function update_bar(bar, share)
    VGA.Surface.update(bar.track, { inset = 0, radius = 1, top = TRACK, bottom = TRACK, alpha = 1 })
    bar.fill:ClearAllPoints()
    bar.fill:SetPoint("TOPLEFT")
    bar.fill:SetPoint("BOTTOMLEFT")
    bar.fill:SetWidth(math.max(1, bar:GetWidth() * share))
    bar.fill:SetShown(share > 0)
    VGA.Surface.update(bar.fill.surface, { inset = 0, radius = 1, top = colours.gold, bottom = colours.gold, alpha = 1 })
end

local function update_words(row, kept, count)
    local size = VGA.Scale.read_draft_size
    row.font = kept.font or VGA.Face.read_font("body")
    row.text:SetFontObject(row.font)
    row.count:SetFontObject(row.font)
    row.count:SetText(count)
    local room = kept.width - size(COLUMN) - size(GAP) - size(COUNT_GAP) - read_width(row, count)
    local lines = read_lines(row, kept.words, room)
    local colour = kept.done and DONE or INK
    row.text:SetText(table.concat(lines, "\n"))
    row.text:SetTextColor(colour[1], colour[2], colour[3])
    row.count:SetTextColor(colour[1], colour[2], colour[3])
    return lines
end

local function update_dot(row, colour, line)
    local size = VGA.Scale.read_draft_size
    row.dot:SetSize(size(DOT), size(DOT))
    row.dot:SetVertexColor(colour[1], colour[2], colour[3], 1)
    row.dot:ClearAllPoints()
    row.dot:SetPoint("CENTER", row, "TOPLEFT", size(COLUMN) / 2, -line / 2)
end

function VGA.ObjectiveRow.read_height(row)
    return row.laid_height or 0
end

function VGA.ObjectiveRow.update(row, plan)
    VGA.Plan.update_kept(row, plan, VGA.ObjectiveRow.PLAN)
    local kept, size = row.plan, VGA.Scale.read_draft_size
    if not kept.width then return end
    local need, have = kept.need or 0, kept.have or 0
    row:SetWidth(kept.width)
    local lines = update_words(row, kept, need > 0 and (have .. "/" .. need) or "")
    local line = math.ceil(row.count:GetStringHeight())
    local lines_height = line * #lines + SPACING * (#lines - 1)
    update_dot(row, kept.colour or INK, line)
    VGA.Grid.update(row.grid, { rows = { { nil, row.text, row.count } }, width = kept.width, start = 0 })
    update_strikes(row, lines, line, kept.done == true)
    row.bar:ClearAllPoints()
    row.bar:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -(lines_height + size(BAR_GAP)))
    row.bar:SetSize(kept.width, size(BAR))
    row.bar:SetShown(not kept.done)
    update_bar(row.bar, need > 0 and math.min(have / need, 1) or 0)
    row.laid_height = lines_height + (kept.done and 0 or size(BAR_GAP) + size(BAR))
    row:SetHeight(row.laid_height)
end
