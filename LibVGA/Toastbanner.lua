-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the toast's form »banner« (K1102, K1104), one of its two forms, as manual/view/vga-toast-brush.html draws it (K1098): the place, the discovery and the rare creature, no rim and no ground but LibVGA's brush stroke (LibVGA/Brush.lua) as opaque as »Hintergrund« says; no head word and no picture; its name centred in »grand«, 21 draft pixels, on one row, never broken, a second line beneath in »grand_small« (K1046, K1047); at least 360 draft pixels wide and wider as the name asks, the stroke's torn ends never stretched. The place and the discovery carry LibVGA's ornament, ten draft pixels into the stroke (plan.ornate, K1037); the kind »rare« its crest, the horned helm above and the spears beneath (Media/RareCrest, Media/RareFoot), 280 wide, set into the stroke. LibVGA's chevron of a creature's kind may stand before the name at the name's size, one draft pixel above its middle, the two centred together (plan.chevron, K1080, K1087), beside its widest row (K1097); its words in the kind's colour where asked (plan.tinted). Its parts lie on a frame of their own, its words and chevron on one above it (K1102). Changing it changes nothing of the notice (LibVGA/Toastnotice.lua). One task: the banner.

-- {K1104} {K1102} {K1098} {K1097} {K1087} {K1080} {K1047} {K1046} {K1037}

local library = LibVGA
local colours = library.colours
local WIDTH = 360
local ACROSS = 8
local DOWN = 14
local CHEVRON_GAP = 0.3
local CHEVRON_RAISE = 1
local CRESTS = { rare = { above = { "RareCrest", 182, 256, 16 }, below = { "RareFoot", 57, 64, 6 } } }
local CREST = { width = 280, picture = 1024 }
local ORNAMENT_INTO = 10

function library.create_toast_banner(toast)
    local banner = { frame = CreateFrame("Frame", nil, toast) }
    banner.frame:SetAllPoints()
    banner.frame:SetFrameLevel(toast:GetFrameLevel() + 1)
    banner.face = CreateFrame("Frame", nil, banner.frame)
    banner.face:SetAllPoints()
    banner.face:SetFrameLevel(toast:GetFrameLevel() + 2)
    banner.brush = library.create_brush(banner.frame)
    banner.crest = { above = banner.frame:CreateTexture(nil, "ARTWORK"), below = banner.frame:CreateTexture(nil, "ARTWORK") }
    banner.ornaments = library.create_ornaments(banner.frame)
    banner.line = library.create_text(banner.face, "grand", colours.ink)
    banner.second = library.create_text(banner.face, "grand_small", colours.quiet)
    banner.line:SetWordWrap(false)
    banner.second:SetWordWrap(false)
    banner.chevron = library.create_chevron(banner.face)
    return banner
end

local function update_chevron(banner, plan)
    local _, size = banner.line:GetFont()
    library.update_chevron(banner.chevron, plan.chevron, size or 0)
    if not banner.chevron:IsShown() then return 0 end
    banner.chevron.gap = math.floor(size * CHEVRON_GAP + 0.5)
    return banner.chevron:GetWidth() + banner.chevron.gap
end

local function read_line_width(line)
    if line.GetWrappedWidth then return line:GetWrappedWidth() end
    return math.min(line:GetStringWidth(), line:GetWidth())
end

local function update_chevron_beside(banner)
    if not banner.chevron:IsShown() then return end
    banner.chevron:ClearAllPoints()
    banner.chevron:SetPoint("RIGHT", banner.line, "CENTER", -(read_line_width(banner.line) / 2 + banner.chevron.gap), library.read_draft_size(CHEVRON_RAISE))
end

local function update_words(banner, toast, plan, shift)
    library.update_text(banner.second, "grand_small", plan.second, "CENTER")
    banner.line:SetTextColor(unpack(plan.tinted and toast.rim or colours.ink))
    local top, step = library.read_draft_size(DOWN), 2
    for _, text in ipairs({ banner.line, banner.second }) do
        if text:IsShown() then
            text:SetWidth(library.read_string_width(text) + 1)
            text:ClearAllPoints()
            text:SetPoint("TOP", toast, "TOP", text == banner.line and shift / 2 or 0, -top)
            top = top + library.read_string_height(text) + step
        end
    end
    return top - step + library.read_draft_size(DOWN)
end

local function update_crest(banner, toast, kind)
    local crests, width = CRESTS[kind] or {}, library.read_draft_size(CREST.width)
    local room = { above = 0, below = 0 }
    for side, texture in pairs(banner.crest) do
        local crest = crests[side]
        texture:SetShown(crest ~= nil)
        texture:ClearAllPoints()
        if crest then
            local height, into = width * crest[2] / CREST.picture, library.read_draft_size(crest[4])
            texture:SetTexture(library.media .. crest[1])
            texture:SetTexCoord(0, 1, 0, crest[2] / crest[3])
            texture:SetSize(width, height)
            if side == "above" then texture:SetPoint("BOTTOM", toast, "TOP", 0, -into) else texture:SetPoint("TOP", toast, "BOTTOM", 0, into) end
            room[side] = height - into
        end
    end
    return room
end

function library.update_toast_banner(banner, toast, plan)
    local draft = library.read_draft_size
    library.update_text(banner.line, "grand", plan.line, "CENTER")
    local shift = update_chevron(banner, plan)
    local height = update_words(banner, toast, plan, shift)
    local wide = math.max(library.read_string_width(banner.line) + shift, banner.second:IsShown() and library.read_string_width(banner.second) or 0)
    local ends = library.update_brush(banner.brush, toast, height, library.read_toast_ground())
    toast:SetSize(math.max(draft(WIDTH), wide + 2 * (ends + draft(ACROSS))), height)
    update_chevron_beside(banner)
    local room = update_crest(banner, toast, plan.kind)
    local around = library.update_ornaments(banner.ornaments, toast, plan.ornate == true, toast.rim, -draft(ORNAMENT_INTO))
    return math.max(room.above, around), math.max(room.below, around)
end
