-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's list of rows (K0565, K1129): the rows of one settings page laid beneath one another - each as high as its kind needs, the rows a heading holds set in by half the pad inside its fieldset with a gap beneath the group, the rows standing together outside a fieldset on one rounded, faintly lighter card in the way of the macOS System Settings (K0565), a hairline beneath each row but the last of its run. update_shown shows each row or not by its own word (when); read_size gives the width and height the shown rows need, the controls' column measured without laying anything; update lays every control to that column and places the rows in their page (plan: parent, top, width) (K1134); read_shown gives the rows shown. How a control counts for the column and takes its width the control says itself (IN_ROW); the list asks its object and nothing else.

-- {K1198} {K1134} {K1130} {K1129} {K0721} {K0565}

local VGA = LibVGA
VGA.RowList = {}
local CARD = { 1, 1, 1 }
local CARD_ALPHA = 0.04

local function read_group_gap()
    return math.floor(VGA.Scale.read_size(0) * 0.6 + 0.5)
end

local function check_member(members, row)
    for _, member in ipairs(members) do
        if member == row then return true end
    end
    return false
end

local function read_group_end(rows, start)
    local members, last = rows[start].members, start
    for index = start + 1, #rows do
        if rows[index].kind == "heading" then return last end
        if not members or check_member(members, rows[index]) then last = index end
    end
    return last
end

local function update_cards(parent, runs)
    parent.cards = parent.cards or {}
    for index, run in ipairs(runs) do
        local card = parent.cards[index]
        if not card then
            card = CreateFrame("Frame", nil, parent)
            card:SetFrameLevel(math.max(parent:GetFrameLevel() - 1, 0))
            card.face = VGA.Surface.create(card, { layer = "BACKGROUND", level = -8 })
            parent.cards[index] = card
        end
        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", run[1], "TOPLEFT")
        card:SetPoint("BOTTOMRIGHT", run[2], "BOTTOMRIGHT")
        card:Show()
        VGA.Surface.update(card.face, { inset = 0, radius = VGA.Scale.read_size(-4), top = CARD, bottom = CARD, alpha = CARD_ALPHA })
    end
    for index = #runs + 1, #parent.cards do parent.cards[index]:Hide() end
end

function VGA.RowList.read_shown(rows)
    local shown = {}
    for _, row in ipairs(rows) do
        if row:IsShown() then shown[#shown + 1] = row end
    end
    return shown
end

local function read_control_width(row)
    local object, control = row.object, row.control
    if not object then return control:GetWidth() end
    if not object.IN_ROW then return 0 end
    return object.read_width(control)
end

local function read_column(rows)
    local column = 0
    for _, row in ipairs(rows) do
        if row.control and row.kind ~= "wide" then column = math.max(column, read_control_width(row)) end
    end
    return column
end

local function update_control(row, column)
    if not row.object then return end
    row.object.update(row.control, row.object.IN_ROW == "fill" and { width = column } or nil)
end

function VGA.RowList.update_shown(rows)
    for _, row in ipairs(rows) do
        if row.when then row:SetShown(row.when(row)) end
    end
end

local function read_height(rows)
    local height = 0
    for _, row in ipairs(VGA.RowList.read_shown(rows)) do
        height = height + VGA.Row.read_height(row) + (row.kind == "heading" and read_group_gap() or 0)
    end
    return height
end

local function read_width(rows)
    local label, wide, column = 0, 0, read_column(rows)
    for _, row in ipairs(rows) do
        label = math.max(label, VGA.Row.read_label_width(row))
        if row.kind == "wide" and row.control then wide = math.max(wide, row.object.read_width(row.control) + 3 * VGA.Scale.read_size(0)) end
    end
    return math.max(math.ceil(label) + column + 3 * VGA.Scale.read_size(0), wide)
end

function VGA.RowList.read_size(rows)
    return read_width(rows), read_height(rows)
end

local function update_runs(runs, row, plain)
    local run = runs[#runs]
    if plain and run and run.open then
        run[2] = row
    elseif plain then
        runs[#runs + 1] = { row, row, open = true }
    elseif run then
        run.open = false
    end
end

VGA.RowList.PLAN = {
    { "parent", "frame" },
    { "top", "number" },
    { "width", "number" },
}

function VGA.RowList.update(rows, plan)
    VGA.Plan.update_kept(rows, plan, VGA.RowList.PLAN)
    local parent, below, half = rows.plan.parent, rows.plan.top or 0, math.floor(VGA.Scale.read_size(0) / 2 + 0.5)
    if not parent then return end
    local shown, group_end, runs, column = VGA.RowList.read_shown(rows), 0, {}, read_column(rows)
    for _, row in ipairs(rows) do update_control(row, column) end
    for index, row in ipairs(shown) do
        local height, heading = VGA.Row.read_height(row), row.kind == "heading"
        local inset = (index <= group_end and not heading) and half or 0
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", parent, "TOPLEFT", inset, -below)
        row:SetPoint("RIGHT", parent, "RIGHT", -inset, 0)
        row:SetHeight(height)
        below = below + height
        if heading then group_end = read_group_end(shown, index) end
        VGA.Row.update(row, { column = column, inset = inset, width = rows.plan.width or parent:GetWidth(), last = heading and shown[group_end] or false })
        row.line:SetShown(index < #shown and index ~= group_end and not heading)
        if index == group_end then below = below + read_group_gap() end
        update_runs(runs, row, not heading and index > group_end)
    end
    update_cards(parent, runs)
end
