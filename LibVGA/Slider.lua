-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's slider as the accepted draft draws it (manual/view/vga-probe.html, .sl): a flat dark track with rounded ends and a fine edge, a rounded gold fill, a round gold thumb ringed in black that rests on its stops - the opacities in steps of ten per cent -, a value between them shown at the nearest, the value grey beside it, in a room as wide as the widest of its words - every stop as it writes it and every word it was given in place of its value, »wie Allgemein« -, at the least the room of »75 %«, so no word runs over its row's frame (K1276). A slider may carry its own way of writing its value (render), as the quest tracker's width in pixels. Its value reaches its owner at most once a frame however fast it is dragged, and once more, through on_settle, when the mouse lets it go (K0554).

-- {K1448} {K1276} {K1163} {K1142} {K1129} {K1128} {K1125} {K0794} {K0319} {K0322} {K0330} {K0337}

local VGA = LibVGA
VGA.Slider = {}
VGA.Slider.IN_ROW = "fill"
local colours = VGA.COLOURS
local DOUBLE_CLICK = 0.35

function VGA.Slider.read_width()
    return math.floor((VGA.Scale.read_size(6) * 2 + VGA.Scale.read_size(-2) + VGA.Scale.read_size(4)) * 1.5 + 0.5)
end

function VGA.Slider.read_tail(slider)
    return (slider.reach or 0) + VGA.Scale.read_size(-2) + (slider.room or VGA.Scale.read_size(4))
end

function VGA.Slider.read_reach(slider)
    return slider.reach or 0
end

local function read_words(slider, stop)
    return slider.render and slider.render(stop) or (math.floor(stop * 100 + 0.5) .. " %")
end

local function read_words_room(slider)
    local font, room = VGA.Face.read_font("small"), VGA.Scale.read_size(4)
    for _, stop in ipairs(slider.stops) do room = math.max(room, VGA.Text.read_sample_width(font, read_words(slider, stop))) end
    for word in pairs(slider.words) do room = math.max(room, VGA.Text.read_sample_width(font, word)) end
    return math.ceil(room)
end

local function update_laid(slider)
    local thumb = VGA.Scale.read_size(0) + 1
    local width = (slider.wanted or VGA.Slider.read_width()) - VGA.Scale.read_size(-2) - (slider.room or VGA.Scale.read_size(4))
    local track = math.max(4, VGA.Scale.read_size(-6) + 1)
    local inset = (thumb - track) / 2
    slider.reach = thumb / 2
    slider:SetSize(width - thumb, thumb)
    slider.rail:ClearAllPoints()
    slider.rail:SetPoint("TOPLEFT", slider, "TOPLEFT", -slider.reach, 0)
    slider.rail:SetPoint("BOTTOMRIGHT", slider, "BOTTOMRIGHT", slider.reach, 0)
    VGA.Surface.update(slider.edge, { inset = inset - 1, radius = track / 2 + 1, top = colours.field_edge, bottom = colours.field_edge, alpha = 1 })
    VGA.Surface.update(slider.track, { inset = inset, radius = track / 2, top = colours.field, bottom = colours.field, alpha = 1 })
    local share = (slider:GetValue() - 1) / math.max(#slider.stops - 1, 1)
    slider.bed:ClearAllPoints()
    slider.bed:SetPoint("LEFT", slider.rail, "LEFT")
    slider.bed:SetSize(math.max((width - thumb) * share + thumb, track), thumb)
    VGA.Surface.update(slider.fill, { inset = inset, radius = track / 2, top = colours.gold, bottom = colours.gold, alpha = 1 })
    slider:GetThumbTexture():SetSize(thumb, thumb)
    slider.label:SetFontObject(VGA.Face.read_font("small"))
    slider.label:ClearAllPoints()
    slider.label:SetPoint("LEFT", slider.rail, "RIGHT", VGA.Scale.read_size(-2), 0)
    local stop = slider.stops[math.floor(slider:GetValue() + 0.5)]
    slider.label:SetText(slider.like or read_words(slider, stop))
end

local function update_flushed(slider)
    slider.waiting = nil
    VGA.Safely.update("slider", slider.on_change, slider, slider.pending)
    VGA.Tick.render({ control = slider })
end

local function update_changed(slider, index)
    update_laid(slider)
    if slider.quiet then return end
    slider.pending = slider.stops[math.floor(index + 0.5)]
    if slider.waiting then return end
    slider.waiting = true
    C_Timer.After(0, function() update_flushed(slider) end)
end

local function update_settled(slider)
    if slider.on_settle then VGA.Safely.update("slider settled", slider.on_settle, slider, slider.stops[math.floor(slider:GetValue() + 0.5)]) end
end

local function update_value(slider, value)
    local position, nearest = 1, math.huge
    for index, stop in ipairs(slider.stops) do
        if math.abs(stop - value) < nearest then position, nearest = index, math.abs(stop - value) end
    end
    slider.quiet = true
    slider:SetValue(position)
    slider.quiet = false
end

local function update_width(slider, width)
    slider.wanted = width
end

local function update_like(slider, like)
    slider.like = like or nil
    if like then slider.words[like] = true end
end

local function update_render(slider, render)
    slider.render = render
end

local function update_on_settle(slider, on_settle)
    slider.on_settle = on_settle
end

local function update_on_reset(slider, on_reset)
    slider.on_reset = on_reset
end

local function update_released(slider)
    update_settled(slider)
    local now = GetTime()
    if slider.on_reset and slider.clicked and now - slider.clicked < DOUBLE_CLICK then VGA.Safely.update("slider reset", slider.on_reset, slider) end
    slider.clicked = now
end

VGA.Slider.PLAN = {
    { "stops", "table" },
    { "on_change", "function" },
    { "on_settle", "function", update_on_settle },
    { "on_reset", "function", update_on_reset },
    { "render", "function", update_render },
    { "like", "string|false", update_like },
    { "value", "number", update_value },
    { "width", "number", update_width },
}

function VGA.Slider.create(parent, plan)
    local stops = plan.stops
    local slider = CreateFrame("Slider", nil, parent)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(1, #stops)
    slider:SetValueStep(1)
    slider:SetObeyStepOnDrag(true)
    slider.stops = stops
    slider.rail = CreateFrame("Frame", nil, slider)
    slider.rail:SetFrameLevel(slider:GetFrameLevel())
    slider.edge = VGA.Surface.create(slider.rail, { layer = "BACKGROUND", level = 0 })
    slider.track = VGA.Surface.create(slider.rail, { layer = "BACKGROUND", level = 1 })
    slider.bed = CreateFrame("Frame", nil, slider.rail)
    slider.fill = VGA.Surface.create(slider.bed, { layer = "BORDER", level = 0 })
    slider:SetThumbTexture(VGA.MEDIA .. "Thumb")
    slider.label = VGA.Text.create(slider, { kind = "small", colour = colours.quiet })
    slider.words = {}
    slider.on_change = plan.on_change
    VGA.Plan.update(slider, plan, VGA.Slider.PLAN)
    slider:SetScript("OnValueChanged", update_changed)
    slider:HookScript("OnMouseUp", update_released)
    return slider
end

function VGA.Slider.update(slider, plan)
    VGA.Plan.update(slider, plan, VGA.Slider.PLAN)
    slider.room = read_words_room(slider)
    update_laid(slider)
end
