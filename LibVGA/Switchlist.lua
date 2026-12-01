-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's list of switches, the layers panel the accepted world map draws (manual/view/vga-map.html, K0806, K0811): a panel on the pop-up menu's ground, rounded, its rows in groups each under a small quiet heading in capitals, each row a word and LibVGA's switch at its right, laid by LibVGA's grid; a row without anything to show yet greyed and not to be switched. Its owner names the groups, the rows' keys and words, which are on and which can be switched, and hears every change by key. Asked to (widget), it lies on LibVGA's widget frame with the widgets' head - the mark and a title - instead of the menu's ground, its ground's strength its owner's where named, as the minimap's filters do at three quarters (K0954, K0956). A row may carry a picture at its left - a sign of the maps with its tint and strength, or a game's own picture in a round gold-rimmed cell for a race's or class's search -, as the minimap's filters do (K0952).

-- {K1147} {K1146} {K1136} {K0956} {K0954} {K0952} {K0811} {K0806}

local VGA = LibVGA
VGA.SwitchList = {}
local colours = VGA.COLOURS
local MENU = { 0.102, 0.11, 0.129 }
local WIDTH = 260
local PAD = 10
local GAP = 8
local PICTURE = 22

local function create_picture(holder, row)
    local picture = holder:CreateTexture(nil, "ARTWORK")
    picture:SetTexture(row.picture)
    picture:SetDesaturated(row.tint ~= nil)
    if row.tint then picture:SetVertexColor(row.tint[1], row.tint[2], row.tint[3], 1) end
    picture:SetAlpha(row.faint or 1)
    if row.round then
        holder.disc = holder:CreateMaskTexture()
        holder.disc:SetTexture(VGA.MEDIA .. "Disc", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        holder.disc:SetAllPoints(picture)
        picture:AddMaskTexture(holder.disc)
        holder.ring = VGA.Ring.create(holder, { layer = "OVERLAY", level = 0, around = picture })
    end
    return picture
end

local function create_row(list, row)
    local made = { key = row.key, enabled = row.enabled ~= false }
    made.holder = CreateFrame("Frame", nil, list)
    made.word = VGA.Text.create(made.holder, { kind = "small", colour = colours.ink })
    made.word:SetText(row.word)
    made.word:SetJustifyH("LEFT")
    if row.picture then made.picture = create_picture(made.holder, row) end
    local function render_switched(_, on) list.on_change(list, row.key, on) end
    made.switch = VGA.Switch.create(list, { on = row.on or false, on_change = render_switched })
    made.switch:EnableMouse(made.enabled)
    made.word:SetAlpha(made.enabled and 1 or 0.4)
    made.switch:SetAlpha(made.enabled and 1 or 0.4)
    return made
end

local function create_ground(parent, widget)
    if not widget then
        local list = CreateFrame("Frame", nil, parent)
        list.menu_ground = VGA.Surface.create(list, { layer = "BACKGROUND", level = 0 })
        return list
    end
    local list = VGA.Frame.create({ parent = parent, head = {} })
    list.widget_title, list.widget_ground = widget.title, widget.ground
    return list
end

VGA.SwitchList.PLAN = {
    { "groups", "table" },
    { "on_change", "function" },
    { "widget", "table" },
}

function VGA.SwitchList.create(parent, plan)
    local list = create_ground(parent, plan.widget)
    list.on_change, list.rows, list.lines = plan.on_change, {}, {}
    for _, group in ipairs(plan.groups) do
        local heading = VGA.Text.create(list, { kind = "small", colour = colours.quiet })
        heading:SetText(VGA.Text.read_capitals(group.heading))
        list.lines[#list.lines + 1] = { heading }
        for _, row in ipairs(group.rows) do
            local made = create_row(list, row)
            list.rows[#list.rows + 1] = made
            list.lines[#list.lines + 1] = { made.holder, made.switch }
        end
    end
    list.grid = VGA.Grid.create(list, { columns = { "rest", "auto" }, gap = GAP, padding = { PAD, PAD, PAD, PAD }, x = { "left", "right" }, row = 26 })
    return list
end

local function update_holder(row)
    local size, gap = VGA.Scale.read_draft_size(PICTURE), VGA.Scale.read_draft_size(GAP)
    local room = row.picture and size + gap or 0
    row.word:SetFontObject(VGA.Face.read_font("small"))
    row.word:ClearAllPoints()
    row.word:SetPoint("LEFT", row.holder, "LEFT", room, 0)
    row.holder:SetSize(room + math.ceil(VGA.Text.read_width(row.word)), size)
    if not row.picture then return end
    row.picture:SetSize(size, size)
    row.picture:ClearAllPoints()
    row.picture:SetPoint("LEFT", row.holder, "LEFT")
    if row.holder.ring then VGA.Ring.update(row.holder.ring, { thickness = 1, colour = colours.gold, alpha = 1, rounding = false }) end
end

function VGA.SwitchList.update(list)
    for _, row in ipairs(list.rows) do
        update_holder(row)
        VGA.Switch.update(row.switch)
    end
    local wanted = VGA.Scale.read_draft_size(WIDTH)
    if list.widget_title then VGA.Frame.update(list, { title = list.widget_title, width = wanted }) end
    local top = VGA.Frame.read_head_height(list)
    VGA.Grid.update(list.grid, { padding = { { pixels = top + VGA.Scale.read_draft_size(PAD) }, PAD, PAD, PAD }, rows = list.lines, width = wanted or false, start = 0 })
    local width, height = VGA.Grid.read_size(list.grid)
    list:SetSize(width, height)
    if list.menu_ground then VGA.Surface.update(list.menu_ground, { inset = 0, radius = VGA.Scale.read_size(-4), top = MENU, bottom = MENU, alpha = 1 }) else VGA.Frame.update(list, list.widget_ground and { fixed = list.widget_ground } or nil) end
end
