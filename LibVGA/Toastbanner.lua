-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the toast's form »banner« (K1102, K1104), one of its two forms, as manual/view/vga-toast-brush.html draws it (K1098): the place, the discovery and the rare creature, no rim and no ground but LibVGA's brush stroke (LibVGA/Brush.lua) as opaque as »Hintergrund« says; no head word and no picture; its name centred in »grand«, 21 draft pixels, on one row, never broken, a second line beneath in »grand_small« (K1046, K1047); at least 360 draft pixels wide and wider as the name asks, the stroke's torn ends never stretched. The place and the discovery carry LibVGA's ornament, ten draft pixels into the stroke (plan.ornate, K1037); the kind »rare« its crest, the horned helm above and the spears beneath (Media/RareCrest, Media/RareFoot), 280 wide, set into the stroke. LibVGA's chevron of a creature's kind may stand before the name at the name's size, one draft pixel above its middle, the two centred together (plan.chevron, K1080, K1087), beside its widest row (K1097); its words in the kind's colour where asked (plan.tinted). Its parts lie on a frame of their own, its words and chevron on one above it (K1102). Changing it changes nothing of the notice (LibVGA/Toastnotice.lua). One task: the banner.

-- {K1198} {K1163} {K1152} {K1151} {K1142} {K1104} {K1102} {K1098} {K1097} {K1087} {K1080} {K1047} {K1046} {K1037}

local VGA = LibVGA
VGA.ToastBanner = {}
VGA.ToastBanner.PLAN = VGA.Toast.PLAN
local colours = VGA.COLOURS
local WIDTH = 360
local ACROSS = 8
local DOWN = 14
local CHEVRON_GAP = 0.3
local CHEVRON_RAISE = 1
local CRESTS = { rare = { above = { "RareCrest", 182, 256, 16 }, below = { "RareFoot", 57, 64, 6 } } }
local CREST = { width = 280, picture = 1024 }
local ORNAMENT_INTO = 10

function VGA.ToastBanner.create(toast)
    local banner = { frame = CreateFrame("Frame", nil, toast) }
    banner.frame:SetAllPoints()
    banner.frame:SetFrameLevel(toast:GetFrameLevel() + 1)
    banner.face = CreateFrame("Frame", nil, banner.frame)
    banner.face:SetAllPoints()
    banner.face:SetFrameLevel(toast:GetFrameLevel() + 2)
    banner.brush = VGA.Brush.create(banner.frame)
    banner.crest = { above = banner.frame:CreateTexture(nil, "ARTWORK"), below = banner.frame:CreateTexture(nil, "ARTWORK") }
    banner.ornaments = VGA.Ornaments.create(banner.frame)
    banner.line = VGA.Text.create(banner.face, { kind = "grand", colour = colours.ink })
    banner.second = VGA.Text.create(banner.face, { kind = "grand_small", colour = colours.quiet })
    banner.line:SetWordWrap(false)
    banner.second:SetWordWrap(false)
    banner.chevron = VGA.Chevron.create(banner.face)
    return banner
end

local function update_line(text, kind, words, across)
    VGA.Text.update(text, { kind = kind, across = across, width = 0, words = words or "", shown = words and true or false })
end

local function update_chevron(banner)
    local _, size = banner.line:GetFont()
    VGA.Chevron.update(banner.chevron, { kind = banner.plan.chevron or false, size = size or 0 })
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
    banner.chevron:SetPoint("RIGHT", banner.line, "CENTER", -(read_line_width(banner.line) / 2 + banner.chevron.gap), VGA.Scale.read_draft_size(CHEVRON_RAISE))
end

local function update_words(banner, toast, shift)
    local plan = banner.plan
    update_line(banner.second, "grand_small", plan.second, "CENTER")
    banner.line:SetTextColor(unpack(plan.tinted and VGA.Toast.read_rim(plan.kind) or colours.ink))
    local top, step = VGA.Scale.read_draft_size(DOWN), 2
    for _, text in ipairs({ banner.line, banner.second }) do
        if text:IsShown() then
            text:SetWidth(VGA.Text.read_width(text) + 1)
            text:ClearAllPoints()
            text:SetPoint("TOP", toast, "TOP", text == banner.line and shift / 2 or 0, -top)
            top = top + VGA.Text.read_height(text) + step
        end
    end
    return top - step + VGA.Scale.read_draft_size(DOWN)
end

local function update_crest(banner, toast, kind)
    local crests, width = CRESTS[kind] or {}, VGA.Scale.read_draft_size(CREST.width)
    local room = { above = 0, below = 0 }
    for side, texture in pairs(banner.crest) do
        local crest = crests[side]
        texture:SetShown(crest ~= nil)
        texture:ClearAllPoints()
        if crest then
            local height, into = width * crest[2] / CREST.picture, VGA.Scale.read_draft_size(crest[4])
            texture:SetTexture(VGA.MEDIA .. crest[1])
            texture:SetTexCoord(0, 1, 0, crest[2] / crest[3])
            texture:SetSize(width, height)
            if side == "above" then texture:SetPoint("BOTTOM", toast, "TOP", 0, -into) else texture:SetPoint("TOP", toast, "BOTTOM", 0, into) end
            room[side] = height - into
        end
    end
    return room
end

function VGA.ToastBanner.update(banner, plan)
    VGA.Plan.update_kept(banner, plan, VGA.ToastBanner.PLAN)
    local toast, kept = banner.frame:GetParent(), banner.plan
    local draft = VGA.Scale.read_draft_size
    update_line(banner.line, "grand", kept.line, "CENTER")
    local shift = update_chevron(banner)
    local height = update_words(banner, toast, shift)
    local wide = math.max(VGA.Text.read_width(banner.line) + shift, banner.second:IsShown() and VGA.Text.read_width(banner.second) or 0)
    VGA.Brush.update(banner.brush, { around = toast, height = height, alpha = VGA.Toast.read_ground() })
    local ends = VGA.Brush.read_ends(banner.brush)
    toast:SetSize(math.max(draft(WIDTH), wide + 2 * (ends + draft(ACROSS))), height)
    update_chevron_beside(banner)
    local room = update_crest(banner, toast, kept.kind)
    VGA.Ornaments.update(banner.ornaments, { around = toast, shown = kept.ornate == true, colour = VGA.Toast.read_rim(kept.kind), away = -draft(ORNAMENT_INTO) })
    local around = VGA.Ornaments.read_room(banner.ornaments)
    banner.above, banner.below = math.max(room.above, around), math.max(room.below, around)
end

function VGA.ToastBanner.read_room(banner)
    return banner.above or 0, banner.below or 0
end
