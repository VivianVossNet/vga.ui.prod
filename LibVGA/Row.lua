-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's settings row (K0565, K0794, K1035, K1092, K1129): one line of a page - its label, the place of its control, its hairline and its applied tick. Made by one maker from a plan: label, kind (plain; heading, in capitals with a fieldset's lines; wide, for a row of pictures), a note beneath the label in the small quiet face, a stripe before both in a colour of its user's, four draft pixels wide and ten clear of the label, a tip shown in the game's tooltip under the mouse with the label in white above it, and its control - the control's object and that control's own plan, which the row hands on and knows nothing more of. How a control stands in a row the control says itself, by its constant IN_ROW: "fill" stands at the column's left and takes the column's width, "left" stands there at its own width, "fit" stands at the right and counts for the column, none stands at the right and does not; a control that keeps room of its own at its right says so by read_room, in place of the tick's (K1134). A row asked for a preview carries LibVGA's eye before its control. update changes what a plan names - label, enabled, active (LibVGA's mark of the active row), members (the rows a heading's fieldset holds), when (whether the row shows), quiet (the label in the quiet ink), part (a control of the page's own, a frame the row then lays as its control, K1134) - and, told its column, lays its own parts; the rows of a page are placed by VGA.RowList. Every row but a heading keeps the room of the applied tick at its right, so a setting shows its tick when applied and nothing moves.

-- {K1198} {K1163} {K1134} {K1133} {K1130} {K1129} {K1092} {K1035} {K0794} {K0779} {K0721} {K0565}

local VGA = LibVGA
VGA.Row = {}
local colours = VGA.COLOURS
local TICK_GAP = 8
local FIELDSET = { 0.235, 0.247, 0.282 }
local STRIPE = { 4, 10 }
local FIELDSET_LINES = { "top_left", "top_right", "left", "right", "bottom" }

local function render_row_tip(row)
    GameTooltip:SetOwner(row, "ANCHOR_TOP")
    GameTooltip:SetText(row.label:GetText(), 1, 1, 1)
    GameTooltip:AddLine(row.tip, colours.ink[1], colours.ink[2], colours.ink[3], true)
    GameTooltip:Show()
end

local function update_row_tip_hidden(row)
    if GameTooltip:GetOwner() == row then GameTooltip:Hide() end
end

local function create_tip(row, tip)
    row.tip = tip
    row:EnableMouse(true)
    row:SetScript("OnEnter", render_row_tip)
    row:SetScript("OnLeave", update_row_tip_hidden)
end

local function create_note(row, note)
    row.note = VGA.Text.create(row, { kind = "small", colour = colours.quiet, words = note })
end

local function create_stripe(row, colour)
    row.stripe = row:CreateTexture(nil, "ARTWORK")
    row.stripe:SetColorTexture(colour[1], colour[2], colour[3], 1)
end

local function create_fieldset(row)
    row.fieldset = {}
    for _, name in ipairs(FIELDSET_LINES) do
        row.fieldset[name] = row:CreateTexture(nil, "BORDER")
        row.fieldset[name]:SetColorTexture(FIELDSET[1], FIELDSET[2], FIELDSET[3], 1)
    end
end

local function create_control(row, plan)
    row.object = plan.control
    row.control = plan.control.create(row, plan.plan)
end

local function update_enabled(row, enabled)
    if not row.blocker then
        row.blocker = CreateFrame("Frame", nil, row)
        row.blocker:SetAllPoints()
        row.blocker:SetFrameLevel(row:GetFrameLevel() + 20)
        row.blocker:EnableMouse(true)
    end
    row:SetAlpha(enabled and 1 or 0.4)
    row.blocker:SetShown(not enabled)
end

local function update_active(row, active)
    if not (active or row.mark) then return end
    row.mark = row.mark or VGA.ActiveMark.create(row, { label = row.label })
    row.active = active
    VGA.ActiveMark.update(row.mark, { on = active })
end

local function update_label(row, label)
    row.label:SetText(row.kind == "heading" and VGA.Text.read_capitals(label) or label)
end

local function update_quiet(row, quiet)
    local colour = quiet and colours.quiet or colours.label
    row.label:SetTextColor(colour[1], colour[2], colour[3], 1)
end

local function update_part(row, part)
    row.control = part
end

local function update_members(row, members)
    row.members = members
end

local function update_when(row, when)
    row.when = when
end

function VGA.Row.create(parent, plan)
    local row, heading = CreateFrame("Frame", nil, parent), plan.kind == "heading"
    row.kind = plan.kind
    row.label = VGA.Text.create(row, { kind = heading and "small" or "body" })
    if heading then create_fieldset(row) end
    if plan.tip then create_tip(row, plan.tip) end
    if plan.note then create_note(row, plan.note) end
    if plan.stripe then create_stripe(row, plan.stripe) end
    row.line = VGA.Hairline.create(row)
    if not heading then row.tick = VGA.Tick.create(row) end
    if plan.control then create_control(row, plan) end
    if plan.on_preview then row.eye = VGA.Eye.create(row, { on_change = plan.on_preview }) end
    VGA.Plan.update(row, plan, VGA.Row.PLAN)
    return row
end

function VGA.Row.read_height(row)
    if row and row.kind == "heading" then return VGA.Scale.read_size(1) + VGA.Scale.read_size(-4) end
    if row and row.kind == "wide" then return VGA.Scale.read_size(0) * 4.4 + 2 * VGA.Scale.read_size(-2) end
    if row and row.note then return VGA.Scale.read_size(2) + VGA.Scale.read_size(-1) + 2 * VGA.Scale.read_size(-2) end
    return VGA.Scale.read_size(2) + 2 * VGA.Scale.read_size(-2)
end

local function read_stripe_room(row)
    if not row.stripe then return 0 end
    return VGA.Scale.read_draft_size(STRIPE[1]) + VGA.Scale.read_draft_size(STRIPE[2])
end

function VGA.Row.read_label_width(row)
    local words = math.max(row.label:GetStringWidth(), row.note and row.note:GetStringWidth() or 0)
    return words + read_stripe_room(row)
end

local function update_fieldset(heading, last, inset)
    local lines, gap = heading.fieldset, math.max(3, VGA.Scale.read_size(-6))
    for _, line in pairs(lines) do line:ClearAllPoints() end
    lines.top_left:SetPoint("LEFT", heading, "LEFT", inset, 0)
    lines.top_left:SetPoint("RIGHT", heading.label, "LEFT", -gap, 0)
    lines.top_right:SetPoint("LEFT", heading.label, "RIGHT", gap, 0)
    lines.top_right:SetPoint("RIGHT", heading, "RIGHT", -inset, 0)
    lines.left:SetPoint("TOPLEFT", heading, "LEFT", inset, 0)
    lines.left:SetPoint("BOTTOMLEFT", last, "BOTTOMLEFT", 0, 0)
    lines.right:SetPoint("TOPRIGHT", heading, "RIGHT", -inset, 0)
    lines.right:SetPoint("BOTTOMRIGHT", last, "BOTTOMRIGHT", 0, 0)
    lines.bottom:SetPoint("BOTTOMLEFT", last, "BOTTOMLEFT")
    lines.bottom:SetPoint("BOTTOMRIGHT", last, "BOTTOMRIGHT")
    lines.top_left:SetHeight(1)
    lines.top_right:SetHeight(1)
    lines.bottom:SetHeight(1)
    lines.left:SetWidth(1)
    lines.right:SetWidth(1)
end

local function update_row_tick(row, pad)
    if not row.tick then return 0 end
    VGA.Tick.update(row.tick)
    row.tick:ClearAllPoints()
    row.tick:SetPoint("RIGHT", row, "RIGHT", -pad, 0)
    return VGA.Tick.read_room() + VGA.Scale.read_draft_size(TICK_GAP)
end

local function update_control_wide(row, pad)
    local plan = row.plan
    local width = plan.width
    row.control:ClearAllPoints()
    row.control:SetPoint("LEFT", row, "LEFT", pad, 0)
    row.object.update(row.control, { width = width and width > 0 and width - 2 * plan.inset - 2 * pad or nil })
end

local function update_control_placed(row, pad, tick, column)
    local control, stands = row.control, row.object and row.object.IN_ROW
    control:ClearAllPoints()
    if stands == "fill" or stands == "left" then
        control:SetPoint("LEFT", row, "RIGHT", -pad - tick - column + (row.object.read_reach and row.object.read_reach(control) or 0), 0)
    else
        control:SetPoint("RIGHT", row, "RIGHT", -pad - (row.object and row.object.read_room and row.object.read_room(control) or tick), 0)
    end
    if not row.eye then return end
    VGA.Eye.update(row.eye)
    row.eye:ClearAllPoints()
    row.eye:SetPoint("RIGHT", control, "LEFT", -pad / 2, 0)
end

local function update_control(row, pad)
    local tick = update_row_tick(row, pad)
    if not row.control then return end
    if row.kind == "wide" then return update_control_wide(row, pad) end
    update_control_placed(row, pad, tick, row.plan.column)
end

local function update_row_look(row, left)
    if row.stripe then
        row.stripe:SetSize(VGA.Scale.read_draft_size(STRIPE[1]), VGA.Scale.read_size(2))
        row.stripe:ClearAllPoints()
        row.stripe:SetPoint("LEFT", row, "LEFT", left, 0)
    end
    left = left + read_stripe_room(row)
    if not row.note then return left end
    row.note:SetFontObject(VGA.Face.read_font("small"))
    row.note:ClearAllPoints()
    row.note:SetPoint("TOPLEFT", row, "LEFT", left, -1)
    return left
end

local function update_row_label(row, pad, inset)
    row.label:SetFontObject(VGA.Face.read_font(row.kind == "heading" and "small" or "body"))
    if row.kind == "heading" then row.label:SetTextColor(unpack(colours.quiet)) end
    row.label:ClearAllPoints()
    local left = row.kind == "heading" and inset + pad - math.max(3, VGA.Scale.read_size(-6)) or update_row_look(row, pad)
    row.label:SetPoint(row.note and "BOTTOMLEFT" or "LEFT", row, "LEFT", left, row.note and 1 or 0)
    if row.mark then VGA.ActiveMark.update(row.mark, { on = row.active }) end
end

local function update_line(row, pad)
    row.line:ClearAllPoints()
    row.line:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", pad, 0)
    row.line:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -pad, 0)
end

local function update_laid(row)
    local pad = VGA.Scale.read_size(0)
    local half = math.floor(pad / 2 + 0.5)
    if row.plan.last then update_fieldset(row, row.plan.last, half) end
    update_row_label(row, pad, half)
    update_control(row, pad)
    update_line(row, pad)
end

VGA.Row.PLAN = {
    { "label", "string", update_label },
    { "kind", "string" },
    { "note", "string" },
    { "stripe", "colour" },
    { "tip", "string" },
    { "control", "table" },
    { "plan", "table" },
    { "on_preview", "function" },
    { "part", "frame", update_part },
    { "quiet", "boolean", update_quiet },
    { "enabled", "boolean", update_enabled },
    { "active", "boolean", update_active },
    { "members", "table", update_members },
    { "when", "function", update_when },
    { "inset", "number" },
    { "width", "number" },
    { "last", "frame|false" },
    { "column", "number", update_laid },
}

function VGA.Row.update(row, plan)
    VGA.Plan.update_kept(row, plan, VGA.Row.PLAN)
    VGA.Plan.update(row, plan, VGA.Row.PLAN)
end
