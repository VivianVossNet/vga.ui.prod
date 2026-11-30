-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the toast's form »notice« (K1102, K1104), one of its two forms, as the accepted catalogue draws it (manual/view/vga-catalogue.html »Toast«, K0772, K0775) and manual/view/vga-toast-colours.html colours it: the boxed notice of quests, rest, mail, bags, trade, gear, PvP, duels, the character's rise and every other - a picture at its left, its head word in small gold capitals, its line beneath and a second where one is given, each broken over as many lines as its words need, never cut off, only the head kept to one line (K1022); on the dark ground as opaque as »Hintergrund« says (K1062), tinted a tenth in its kind's colour (K1065), in a fine line - its rim and the black outline round it rings with nothing inside (library.create_ring with a rounding, K1064) -, its corners parallel to its gold corner's arc (K1051), 360 wide; LibVGA's green tick at its right for a thing done, its room kept in every notice (K1039, K1042); the ornament above and beneath where its user asks (plan.ornate, K1037). Its parts lie on a frame of their own, its picture, words and tick on one above it, so the ground never lies over the words (K1102). Changing it changes nothing of the banner (LibVGA/Toastbanner.lua). One task: the boxed notice.

-- {K1104} {K1102} {K1065} {K1064} {K1062} {K1051} {K1042} {K1039} {K1037} {K1034} {K1033} {K1022} {K0794} {K0775} {K0772}

local library = LibVGA
local colours = library.colours
local WIDTH = 360
local PICTURE = 26
local PAD = 12
local GROUND = { 0.039, 0.043, 0.051 }
local TINT = 0.1
local BLACK = { 0, 0, 0 }
local CLEAR = 4

function library.create_toast_notice(toast)
    local notice = { frame = CreateFrame("Frame", nil, toast) }
    notice.frame:SetAllPoints()
    notice.frame:SetFrameLevel(toast:GetFrameLevel() + 1)
    notice.face = CreateFrame("Frame", nil, notice.frame)
    notice.face:SetAllPoints()
    notice.face:SetFrameLevel(toast:GetFrameLevel() + 2)
    notice.outline_place = CreateFrame("Frame", nil, notice.frame)
    notice.edge_place = CreateFrame("Frame", nil, notice.frame)
    notice.outline = library.create_ring(notice.frame, "BACKGROUND", 0, notice.outline_place)
    notice.edge = library.create_ring(notice.frame, "BACKGROUND", 1, notice.edge_place)
    notice.ground = library.create_surface(notice.frame, "BACKGROUND", 2)
    notice.tint = library.create_surface(notice.frame, "BACKGROUND", 3)
    notice.ornaments = library.create_ornaments(notice.frame)
    notice.picture = notice.face:CreateTexture(nil, "ARTWORK")
    notice.head = library.create_text(notice.face, "caption", colours.gold)
    notice.line = library.create_text(notice.face, "body", colours.ink)
    notice.second = library.create_text(notice.face, "small", colours.quiet)
    notice.head:SetWordWrap(false)
    notice.line:SetWordWrap(true)
    notice.second:SetWordWrap(true)
    notice.tick = library.create_tick(notice.face)
    notice.corner = library.create_corner(notice.frame)
    notice.corner:EnableMouse(false)
    return notice
end

local function update_ring_place(place, toast, out)
    local away = library.read_whole_pixels(out, toast)
    place:ClearAllPoints()
    place:SetPoint("TOPLEFT", toast, "TOPLEFT", -away, away)
    place:SetPoint("BOTTOMRIGHT", toast, "BOTTOMRIGHT", away, -away)
end

local function update_frame(notice, toast, rim)
    local radius = library.read_corner_parallel_radius()
    update_ring_place(notice.outline_place, toast, 2)
    update_ring_place(notice.edge_place, toast, 1)
    library.update_ring(notice.outline, 1, BLACK, 1, radius + 2)
    library.update_ring(notice.edge, 1, rim, 1, radius + 1)
    library.update_surface(notice.ground, 0, radius, GROUND, GROUND, library.read_toast_ground())
    library.update_surface(notice.tint, 0, radius, rim, rim, TINT)
end

local function update_tick(notice, toast, plan, pad)
    library.update_tick(notice.tick)
    notice.tick:ClearAllPoints()
    notice.tick:SetPoint("RIGHT", toast, "RIGHT", -pad, 0)
    if plan.done then library.update_tick_kept(notice.tick) else notice.tick.picture:SetAlpha(0) end
end

local function update_words(notice, toast, plan, left, room)
    library.update_text(notice.head, "caption", plan.head and library.read_capitals(plan.head) or nil)
    library.update_text(notice.line, "body", plan.line)
    notice.line:SetTextColor(unpack(plan.tinted and toast.rim or colours.ink))
    library.update_text(notice.second, "small", plan.second)
    local top, step = library.read_draft_size(PAD), 2
    for _, text in ipairs({ notice.head, notice.line, notice.second }) do
        if text:IsShown() then
            text:SetWidth(room)
            text:ClearAllPoints()
            text:SetPoint("TOPLEFT", toast, "TOPLEFT", left, -top)
            top = top + library.read_string_height(text) + step
        end
    end
    return top - step
end

function library.update_toast_notice(notice, toast, plan)
    local draft = library.read_draft_size
    local width, pad, picture = draft(WIDTH), draft(PAD), draft(PICTURE)
    update_frame(notice, toast, toast.rim)
    notice.picture:SetTexture(plan.picture or library.media .. "Mark")
    notice.picture:SetSize(picture, picture)
    notice.picture:ClearAllPoints()
    notice.picture:SetPoint("LEFT", toast, "LEFT", pad, 0)
    update_tick(notice, toast, plan, pad)
    local left = pad + picture + draft(10)
    local bottom = update_words(notice, toast, plan, left, width - 2 * pad - picture - 2 * draft(10) - library.read_tick_room())
    toast:SetSize(width, math.max(picture + 2 * pad, bottom + pad))
    library.update_corner(notice.corner)
    local around = library.update_ornaments(notice.ornaments, toast, plan.ornate == true, toast.rim, CLEAR)
    return around, around
end
