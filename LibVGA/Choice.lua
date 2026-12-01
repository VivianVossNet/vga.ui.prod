-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's segmented choice, the chosen part in gold; one size for every part, the weight alone changing, every part as wide as the widest in its bold state, or as a given width allows, so a choice moves nothing; a part may show an icon in place of its word, the word then its tooltip; the parts joined over a black ground, its outer corners rounded, as vga-scale.html and vga-probe.html's .vt-seg draw it. A choice of off and on is a switch instead, in the way of macOS: a rounded track, gold while on, a light knob at its end (K0565). Its parts can be named anew and their number changed (VGA.Choice.update with labels), and a choice marked natural gives each part its own width where equal parts would not fit (K0634). Given a most width, a choice wider than that gives every part an equal share and its word ends in »…« (K0637). Every part's width, place and the seam between parts lie on whole screen pixels, so no part slides half over its neighbour and leaves a hairline (K0653).

-- {K1142} {K1129} {K1128} {K1125} {K0794} {K0256} {K0330} {K0334} {K0337} {K0409} {K0565} {K0634} {K0637} {K0653}

local VGA = LibVGA
VGA.Choice = {}
VGA.Choice.IN_ROW = "fill"
local colours = VGA.COLOURS
local PART_LOW = { 0.125, 0.133, 0.153 }
local CHOSEN_LOW = { 0.765, 0.588, 0.184 }

local function render_tip(button)
    GameTooltip:SetOwner(button, "ANCHOR_TOP")
    GameTooltip:AddLine(button.tip, colours.ink[1], colours.ink[2], colours.ink[3])
    GameTooltip:Show()
end

local function update_tip_left()
    GameTooltip:Hide()
end

local function create_icon(button, label)
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetTexture(VGA.MEDIA .. label.icon)
    button.icon:SetPoint("CENTER")
    button.tip = label.tip
    button:SetScript("OnEnter", render_tip)
    button:SetScript("OnLeave", update_tip_left)
end

local function read_part_width(button, pad)
    if button.icon then return VGA.Scale.read_size(1) + 2 * pad end
    return math.ceil(VGA.Text.read_sample_width(VGA.Face.read_font("caption"), button.text:GetText() or "")) + 2 * pad
end

local update_laid

local function render_part(button)
    local choice = button:GetParent()
    choice.chosen = button.index
    update_laid(choice)
    if choice.on_choose then choice.on_choose(choice, button.index) end
    VGA.Tick.render({ control = choice })
end

local function create_part(choice, index, label)
    local button = CreateFrame("Button", nil, choice)
    button.index = index
    button.face = button:CreateTexture(nil, "BACKGROUND")
    button.face:SetAllPoints()
    button.face:SetColorTexture(1, 1, 1, 1)
    button.text = VGA.Text.create(button, { kind = "small" })
    button.text:SetPoint("CENTER")
    if type(label) == "table" then create_icon(button, label) else button.text:SetText(label) end
    button:SetScript("OnClick", render_part)
    return button
end

local function read_parts(choice)
    local parts = {}
    for index = 1, choice.count or #choice.buttons do parts[index] = choice.buttons[index] end
    return parts
end

function VGA.Choice.read_width(choice)
    local pad, widest = VGA.Scale.read_size(-2), 0
    local parts, total = read_parts(choice), 0
    for _, button in ipairs(parts) do
        local own = read_part_width(button, pad)
        widest, total = math.max(widest, own), total + own
    end
    if choice.natural then return total + #parts - 1 end
    return widest * #parts + #parts - 1
end

local function update_part_look(button, chosen)
    local low, high, ink = PART_LOW, colours.edge, colours.quiet
    if chosen then low, high, ink = CHOSEN_LOW, colours.gold_high, colours.dark_ink end
    button.text:SetFontObject(VGA.Face.read_font(chosen and "caption" or "small"))
    button.face:SetGradient("VERTICAL", VGA.Surface.read_game_colour(low), VGA.Surface.read_game_colour(high))
    button.text:SetTextColor(unpack(ink))
    if not button.icon then return end
    button.icon:SetVertexColor(ink[1], ink[2], ink[3], 1)
    button.icon:SetSize(VGA.Scale.read_size(1), VGA.Scale.read_size(1))
end

local function update_part_cut(button, own, pad)
    button.text:SetWidth(own - 2 * pad)
    button.text:SetWordWrap(false)
end

local function update_part_placed(choice, button, own, x, height)
    button:ClearAllPoints()
    button:SetSize(own, VGA.Scale.read_whole_pixels(height, choice))
    button:SetPoint("LEFT", choice, "LEFT", x, 0)
end

local function update_ground(choice)
    local radius = VGA.Scale.read_size(-6)
    VGA.Surface.update(choice.ground, { inset = -1, radius = radius + 1, top = colours.black, bottom = colours.black, alpha = 1 })
    VGA.Notches.update(choice.notches, { around = choice, radius = radius, colour = colours.black })
end

function update_laid(choice)
    local parts = read_parts(choice)
    local height, count, pad = VGA.Scale.read_size(2), #parts, VGA.Scale.read_size(-2)
    local needed = VGA.Choice.read_width(choice)
    local width = math.floor((math.max(choice.wanted or 0, needed) - (count - 1)) / count)
    local cut = choice.most and needed > choice.most and math.floor((choice.most - (count - 1)) / count)
    local x, seam = 0, VGA.Scale.read_whole_pixels(1, choice)
    for index, button in ipairs(parts) do
        button.text:SetWidth(0)
        local own = cut or (choice.natural and read_part_width(button, pad)) or width
        if cut then update_part_cut(button, own, pad) end
        own = VGA.Scale.read_whole_pixels(own, choice)
        update_part_look(button, index == choice.chosen)
        update_part_placed(choice, button, own, x, height)
        x = x + own + seam
    end
    choice:SetSize(x - seam, VGA.Scale.read_whole_pixels(height, choice))
    update_ground(choice)
end

local function update_labels(choice, labels)
    for index, label in ipairs(labels) do
        if not choice.buttons[index] then
            choice.buttons[index] = create_part(choice, index, label)
        elseif type(label) == "string" then
            choice.buttons[index].text:SetText(label)
        end
        choice.buttons[index]:Show()
    end
    for index = #labels + 1, #choice.buttons do choice.buttons[index]:Hide() end
    choice.count = #labels
end

local function update_chosen(choice, chosen)
    choice.chosen = chosen
end

local function update_natural(choice, natural)
    choice.natural = natural
end

local function update_most(choice, most)
    choice.most = most or nil
end

local function update_width(choice, width)
    choice.wanted = width
end

VGA.Choice.PLAN = {
    { "on_choose", "function" },
    { "labels", "table", update_labels },
    { "chosen", "number", update_chosen },
    { "natural", "boolean", update_natural },
    { "most", "number|false", update_most },
    { "width", "number", update_width },
}

function VGA.Choice.create(parent, plan)
    local choice = CreateFrame("Frame", nil, parent)
    choice.ground = VGA.Surface.create(choice, { layer = "BACKGROUND", level = 0 })
    choice.rounding = CreateFrame("Frame", nil, choice)
    choice.rounding:SetAllPoints()
    choice.rounding:SetFrameLevel(choice:GetFrameLevel() + 3)
    choice.notches = VGA.Notches.create(choice.rounding, { layer = "OVERLAY", level = 0 })
    choice.buttons, choice.on_choose = {}, plan.on_choose
    VGA.Plan.update(choice, plan, VGA.Choice.PLAN)
    return choice
end

function VGA.Choice.update(choice, plan)
    VGA.Plan.update(choice, plan, VGA.Choice.PLAN)
    update_laid(choice)
end
