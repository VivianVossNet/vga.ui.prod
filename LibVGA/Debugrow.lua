-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's debug row, one entry of the debug console as the accepted draft draws it (manual/view/vga-debug.html B, K0919): a button thirty draft pixels high on a faint ground of its kind - red for an error, a muted gold for a blocked action, none for a message -, a chevron pointing right (LibVGA's open-or-closed arrow, VGA.Disclosure, K1249), down when open, a small disc of its kind with »!« or »i«, the text in a light shade of its kind ended in »…«, its source quiet beside it, the counter as LibVGA's chip of its kind and the time last seen; a gold stroke at its left while it is new. Open, beneath it, the whole text and its stack in LibVGA's copy field in the input skin (VGA.CopyField, K1244), laid above the detail's ground so its frame shows (K0920), read and marked but not changed, the first and last time beneath and »Markieren«, which marks the field for Ctrl+C. Its owner gives it the entry and the width and hears a click; it gives back its height. One task: show one entry.

-- {K1249} {K1244} {K1198} {K1163} {K1154} {K0920} {K0919}

local VGA = LibVGA
VGA.DebugRow = {}
VGA.DebugRow.PLAN = {
    { "on_click", "function" },
    { "entry", "table" },
    { "width", "number" },
}
local colours = VGA.COLOURS
local ROW, DISC, CHEVRON, STROKE = 30, 14, 10, 2
local SIDE, GAP, FIELD_PAD, INDENT = 12, 8, 10, 44
local KINDS = {
    error = { chip = "red", ground = colours.red, shade = 0.06, ink = colours.red_ink, sign = "!" },
    blocked = { chip = "gold", ground = colours.gold, shade = 0.05, ink = colours.gold_ink, sign = "!" },
    test = { chip = "blue", ink = colours.silver, sign = "i" },
}

local function render_marked(button)
    VGA.CopyField.render_marked(button:GetParent().field)
end

local function create_detail(row)
    local detail = CreateFrame("Frame", nil, row:GetParent())
    detail.ground = detail:CreateTexture(nil, "BACKGROUND")
    detail.ground:SetAllPoints()
    detail.ground:SetColorTexture(0.031, 0.035, 0.043, 1)
    detail.field = VGA.CopyField.create(detail, { skin = true, pad = { FIELD_PAD, FIELD_PAD } })
    detail.times = VGA.Text.create(detail, { kind = "small", colour = colours.quiet })
    detail.mark = VGA.Button.create(detail, { words = VGA.TEXTS.debug_mark_one, kind = "plain", on_click = render_marked })
    return detail
end

function VGA.DebugRow.create(parent, plan)
    local on_click = plan.on_click
    local row = CreateFrame("Button", nil, parent)
    row.ground = row:CreateTexture(nil, "BACKGROUND")
    row.ground:SetAllPoints()
    row.stroke = row:CreateTexture(nil, "ARTWORK")
    row.stroke:SetColorTexture(colours.gold[1], colours.gold[2], colours.gold[3], 1)
    row.chevron = VGA.Disclosure.create(row)
    row.disc = row:CreateTexture(nil, "ARTWORK")
    row.disc:SetTexture(VGA.MEDIA .. "Disc")
    row.sign = VGA.Text.create(row, { kind = "small", colour = colours.ground })
    row.text = VGA.Text.create(row, { kind = "small", colour = colours.ink })
    row.text:SetWordWrap(false)
    row.text:SetJustifyH("LEFT")
    row.source = VGA.Text.create(row, { kind = "small", colour = colours.quiet })
    row.count = VGA.Chip.create(row)
    row.time = VGA.Text.create(row, { kind = "small", colour = colours.quiet })
    row.line = VGA.Hairline.create(row)
    row.detail = create_detail(row)
    row:SetScript("OnClick", on_click)
    return row
end

local function update_look(row, entry, look)
    local ground = look.ground or colours.black
    row.ground:SetColorTexture(ground[1], ground[2], ground[3], look.shade or 0)
    row.stroke:SetShown(entry.new == true)
    local disc = VGA.Chip.read_colour(look.chip)
    row.disc:SetVertexColor(disc[1], disc[2], disc[3], 1)
    row.sign:SetText(look.sign)
    row.text:SetText(entry.text:match("^[^\n]*"))
    row.text:SetTextColor(look.ink[1], look.ink[2], look.ink[3], 1)
    row.source:SetText(entry.source or "")
    VGA.Chip.update(row.count, { kind = look.chip or "grey", arrow = false, figure = (tostring(entry.count)) or "" })
    row.time:SetText(entry.last or "")
    VGA.Disclosure.update(row.chevron, { way = row.open and "down" or "right" })
end

local function update_parts(row, width)
    local draft, height = VGA.Scale.read_draft_size, VGA.Scale.read_draft_size(ROW)
    local side, gap, disc, chevron = draft(SIDE), draft(GAP), draft(DISC), draft(CHEVRON)
    row:SetSize(width, height)
    row.stroke:ClearAllPoints()
    row.stroke:SetPoint("TOPLEFT")
    row.stroke:SetPoint("BOTTOMLEFT")
    row.stroke:SetWidth(draft(STROKE))
    VGA.Disclosure.update(row.chevron, { size = chevron, colour = colours.quiet })
    row.chevron:ClearAllPoints()
    row.chevron:SetPoint("LEFT", row, "LEFT", side, 0)
    row.disc:SetSize(disc, disc)
    row.disc:ClearAllPoints()
    row.disc:SetPoint("LEFT", row.chevron, "RIGHT", gap, 0)
    row.sign:SetPoint("CENTER", row.disc, "CENTER", 0, 0)
    row.time:ClearAllPoints()
    row.time:SetPoint("RIGHT", row, "RIGHT", -side, 0)
    row.count:ClearAllPoints()
    row.count:SetPoint("RIGHT", row.time, "LEFT", -gap, 0)
    row.source:ClearAllPoints()
    row.source:SetPoint("RIGHT", row.count, "LEFT", -gap, 0)
    row.text:ClearAllPoints()
    row.text:SetPoint("LEFT", row.disc, "RIGHT", gap, 0)
    row.text:SetPoint("RIGHT", row.source, "LEFT", -gap, 0)
    row.line:ClearAllPoints()
    row.line:SetPoint("BOTTOMLEFT")
    row.line:SetPoint("BOTTOMRIGHT")
end

local function update_detail(row, entry, width)
    local detail, draft = row.detail, VGA.Scale.read_draft_size
    detail:SetShown(row.open == true)
    if not row.open then return 0 end
    local inner, gap = width - draft(INDENT) - draft(SIDE), draft(GAP)
    VGA.CopyField.update(detail.field, { words = entry.detail, width = inner })
    local field = VGA.CopyField.read_height(detail.field)
    detail.field:ClearAllPoints()
    detail.field:SetPoint("TOPLEFT", detail, "TOPLEFT", draft(INDENT), -gap)
    VGA.Button.update(detail.mark)
    detail.mark:ClearAllPoints()
    detail.mark:SetPoint("TOPRIGHT", detail.field, "BOTTOMRIGHT", 0, -gap)
    detail.times:SetText(string.format(VGA.TEXTS.debug_times, entry.first, entry.last))
    detail.times:ClearAllPoints()
    detail.times:SetPoint("LEFT", detail.field, "BOTTOMLEFT", 0, -gap - detail.mark:GetHeight() / 2)
    local height = gap + field + gap + detail.mark:GetHeight() + gap
    detail:SetSize(width, height)
    return height
end

function VGA.DebugRow.update(row, plan)
    VGA.Plan.update_kept(row, plan, VGA.DebugRow.PLAN)
    local entry, width = row.plan.entry, row.plan.width
    if not entry then return end
    row.entry = entry
    local look = KINDS[entry.kind] or KINDS.test
    update_parts(row, width)
    update_look(row, entry, look)
    row.high, row.deep = row:GetHeight(), update_detail(row, entry, width)
end

function VGA.DebugRow.read_size(row)
    return row.high, row.deep
end
