-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's sidebar as manual/view/vga-settings-apple.html draws it (K0565), in the way of the macOS System Settings: a column at the dialog's left on a faintly lighter ground, its entries in groups, each group under a small quiet heading in capitals, a last group set apart by a thin line without a heading; an entry a small picture and its word, the column as wide as its widest word needs with the same room after the word as before the picture (K0566), the chosen one on a gold rounded ground with dark ink, the others quiet, lighter under the mouse; a count at an entry's right, quiet, red as an alert, dark on the chosen; entries that can be hidden, a group without one shown losing its heading (K0632); the column as wide as its fixed entries and a count's room need, never as wide as a free entry's word - a saved search's name -, a word too long ending in »…«, so no content changes a dialog's size (K0637). The chosen entry keeps its word's size, only bolder (K0627). Its look - the gold rounded ground, the dark bold word - is LibVGA's one look for whatever is chosen or active (K0778). A right click on an entry is passed to plan.on_menu with its key and chooses nothing (K1328). An object of its own since K1136: VGA.Sidebar.create(parent, plan) with groups and on_choose, update with chosen, update_entry with title, shown, count and alert, read_width, read_height.

-- {K1328} {K1198} {K1163} {K1152} {K1136} {K0778} {K0565} {K0566} {K0627} {K0632} {K0637}

local VGA = LibVGA
VGA.Sidebar = {}
local colours = VGA.COLOURS
local GROUND = { 1, 1, 1, 0.03 }
local LINE = { 0.137, 0.149, 0.173 }
local DARK = { 0.102, 0.078, 0.031 }
local HOVER = 0.06
local ALERT = VGA.COLOURS.red
local COUNT_ROOM = "999"

local function update_chosen(ground, text, on, hovered)
    local ink = on and DARK or (hovered and colours.ink or colours.label)
    text:SetTextColor(ink[1], ink[2], ink[3], 1)
    text:SetFontObject(VGA.Face.read_font(on and "bold" or "body"))
    local fill = on and colours.gold or { 1, 1, 1 }
    VGA.Surface.update(ground, { inset = 0, radius = VGA.Scale.read_size(-4), top = fill, bottom = fill, alpha = (on and 1 or (hovered and HOVER or 0)) or 1 })
    return ink
end

local function update_entry_look(entry)
    local on = entry.sidebar.chosen == entry.key
    local ink = update_chosen(entry.ground, entry.text, on, entry.hovered)
    entry.icon:SetVertexColor(ink[1], ink[2], ink[3], on and 0.7 or 1)
    local count = on and DARK or (entry.alert and ALERT or colours.quiet)
    entry.count:SetFontObject(VGA.Face.read_font("small"))
    entry.count:SetTextColor(count[1], count[2], count[3], 1)
end

local function update_entered(entry)
    entry.hovered = true
    update_entry_look(entry)
end

local function update_left(entry)
    entry.hovered = nil
    update_entry_look(entry)
end

local function render_chosen(entry, button)
    if button == "RightButton" then
        if entry.sidebar.on_menu then entry.sidebar.on_menu(entry.sidebar, entry.key) end
        return
    end
    entry.sidebar.chosen = entry.key
    for _, other in ipairs(entry.sidebar.entries) do update_entry_look(other) end
    entry.sidebar.on_choose(entry.sidebar, entry.key)
end

local function create_entry(sidebar, item)
    local entry = CreateFrame("Button", nil, sidebar)
    entry.sidebar, entry.key, entry.free = sidebar, item.key, item.free
    entry.ground = VGA.Surface.create(entry, { layer = "BACKGROUND", level = 0 })
    entry.icon = entry:CreateTexture(nil, "ARTWORK")
    entry.icon:SetTexture(VGA.MEDIA .. item.icon)
    entry.text = VGA.Text.create(entry, { kind = "body" })
    entry.text:SetText(item.title)
    entry.text:SetWordWrap(false)
    entry.text:SetJustifyH("LEFT")
    entry.count = VGA.Text.create(entry, { kind = "small", colour = colours.quiet })
    entry.count:SetPoint("RIGHT", entry, "RIGHT", -VGA.Scale.read_size(-2), 0)
    entry:SetScript("OnEnter", update_entered)
    entry:SetScript("OnLeave", update_left)
    entry:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    entry:SetScript("OnClick", render_chosen)
    return entry
end

function VGA.Sidebar.create(parent, plan)
    local groups = plan.groups
    local sidebar = CreateFrame("Frame", nil, parent)
    sidebar.ground = sidebar:CreateTexture(nil, "BACKGROUND")
    sidebar.ground:SetAllPoints()
    sidebar.ground:SetColorTexture(GROUND[1], GROUND[2], GROUND[3], GROUND[4])
    sidebar.edge = sidebar:CreateTexture(nil, "BORDER")
    sidebar.edge:SetColorTexture(LINE[1], LINE[2], LINE[3], 1)
    sidebar.on_choose, sidebar.on_menu, sidebar.groups, sidebar.entries = plan.on_choose, plan.on_menu, {}, {}
    for index, group in ipairs(groups) do
        local made = { items = {} }
        if group.title then
            made.heading = VGA.Text.create(sidebar, { kind = "caption", colour = colours.quiet })
            made.heading:SetText(VGA.Text.read_capitals(group.title))
        else
            made.line = sidebar:CreateTexture(nil, "BORDER")
            made.line:SetColorTexture(LINE[1], LINE[2], LINE[3], 1)
        end
        for _, item in ipairs(group.entries) do
            local entry = create_entry(sidebar, item)
            made.items[#made.items + 1] = entry
            sidebar.entries[#sidebar.entries + 1] = entry
        end
        sidebar.groups[index] = made
    end
    return sidebar
end

local function update_entry(entry, plan)
    if plan.title ~= nil then entry.text:SetText(plan.title) end
    if plan.shown ~= nil then entry:SetShown(plan.shown) end
    if plan.count ~= nil then entry.count:SetText(plan.count or "") end
    if plan.alert ~= nil then entry.alert = plan.alert end
    update_entry_look(entry)
end

function VGA.Sidebar.update_entry(sidebar, key, plan)
    for _, entry in ipairs(sidebar.entries) do
        if entry.key == key then update_entry(entry, plan) end
    end
end

local function read_count_room(entry)
    local shown = entry.count:GetText()
    entry.count:SetFontObject(VGA.Face.read_font("small"))
    entry.count:SetText(COUNT_ROOM)
    local room = math.ceil(entry.count:GetStringWidth())
    entry.count:SetText(shown or "")
    return room
end

function VGA.Sidebar.read_width(sidebar)
    local widest, pad = 0, VGA.Scale.read_size(-2)
    for _, entry in ipairs(sidebar.entries) do
        if not entry.free then
            entry.text:SetWidth(0)
            for _, font in ipairs({ "bold", "body" }) do
                entry.text:SetFontObject(VGA.Face.read_font(font))
                widest = math.max(widest, math.ceil(entry.text:GetStringWidth()) + read_count_room(entry) + pad)
            end
            entry.text:SetFontObject(VGA.Face.read_font(sidebar.chosen == entry.key and "bold" or "body"))
        end
    end
    return 2 * pad + VGA.Scale.read_size(0) + pad + widest + 2 * pad + 1
end

local function update_heading(sidebar, made, top, pad)
    if made.heading then
        made.heading:SetFontObject(VGA.Face.read_font("caption"))
        made.heading:ClearAllPoints()
        made.heading:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 2 * pad, -top - pad)
        return top + pad + math.ceil(made.heading:GetStringHeight()) + pad / 2
    end
    made.line:ClearAllPoints()
    made.line:SetPoint("TOPLEFT", sidebar, "TOPLEFT", pad, -top - pad)
    made.line:SetPoint("TOPRIGHT", sidebar, "TOPRIGHT", -pad, -top - pad)
    made.line:SetHeight(1)
    return top + 2 * pad
end

local function read_shown_entries(made)
    local shown = {}
    for _, entry in ipairs(made.items) do
        if entry:IsShown() then shown[#shown + 1] = entry end
    end
    return shown
end

local function update_entry_place(sidebar, entry, top, pad, height, icon)
    entry:ClearAllPoints()
    entry:SetPoint("TOPLEFT", sidebar, "TOPLEFT", pad, -top)
    entry:SetPoint("TOPRIGHT", sidebar, "TOPRIGHT", -pad, -top)
    entry:SetHeight(height)
    entry.icon:SetSize(icon, icon)
    entry.icon:ClearAllPoints()
    entry.icon:SetPoint("LEFT", entry, "LEFT", pad, 0)
    entry.text:ClearAllPoints()
    entry.text:SetPoint("LEFT", entry.icon, "RIGHT", pad, 0)
    entry.text:SetPoint("RIGHT", entry, "RIGHT", -(2 * pad + read_count_room(entry)), 0)
    update_entry_look(entry)
    return top + height + 2
end

local function update_chosen_key(sidebar, chosen)
    sidebar.chosen = chosen
end

VGA.Sidebar.PLAN = {
    { "groups", "table" },
    { "on_choose", "function" },
    { "on_menu", "function" },
    { "chosen", "string", update_chosen_key },
    { "title", "string" },
    { "shown", "boolean" },
    { "count", "number|false" },
    { "alert", "boolean" },
}

function VGA.Sidebar.read_height(sidebar)
    return sidebar.height or 0
end

local function update_laid(sidebar)
    local pad, height, icon = VGA.Scale.read_size(-2), VGA.Scale.read_size(3), VGA.Scale.read_size(0)
    local top = pad
    for _, made in ipairs(sidebar.groups) do
        local shown = read_shown_entries(made)
        if made.heading then made.heading:SetShown(#shown > 0) end
        if #shown > 0 then top = update_heading(sidebar, made, top, pad) end
        for _, entry in ipairs(shown) do top = update_entry_place(sidebar, entry, top, pad, height, icon) end
    end
    sidebar.edge:ClearAllPoints()
    sidebar.edge:SetPoint("TOPRIGHT")
    sidebar.edge:SetPoint("BOTTOMRIGHT")
    sidebar.edge:SetWidth(1)
    sidebar.height = top + pad
end

function VGA.Sidebar.update(sidebar, plan)
    VGA.Plan.update(sidebar, plan, VGA.Sidebar.PLAN)
    update_laid(sidebar)
end
