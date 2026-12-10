-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the toast's form »notice« (K1102, K1104), one of its two forms, as the accepted catalogue draws it (manual/view/vga-catalogue.html »Toast«, K0772, K0775) and manual/view/vga-toast-colours.html colours it: the boxed notice of quests, rest, mail, bags, trade, gear, PvP, duels, the character's rise and every other - a picture at its left - a path, or one of the game's atlases (K1336) -, its head word in small gold capitals, its line beneath and a second where one is given, each broken over as many lines as its words need, never cut off, only the head kept to one line (K1022); on the dark ground as opaque as »Hintergrund« says (K1062), tinted a tenth in its kind's colour (K1065), in a fine line - its rim and the black outline round it rings with nothing inside (VGA.Surface.create_ring with a rounding, K1064) -, its corners parallel to its gold corner's arc (K1051), 360 wide; LibVGA's green tick at its right for a thing done, its room kept in every notice (K1039, K1042); the ornament above and beneath where its user asks (plan.ornate, K1037). Its parts lie on a frame of their own, its picture, words and tick on one above it, so the ground never lies over the words (K1102). Changing it changes nothing of the banner (LibVGA/Toastbanner.lua). One task: the boxed notice.

-- {K1336} {K1198} {K1163} {K1152} {K1151} {K1143} {K1142} {K1104} {K1102} {K1065} {K1064} {K1062} {K1051} {K1042} {K1039} {K1037} {K1034} {K1033} {K1022} {K0794} {K0775} {K0772}

local VGA = LibVGA
VGA.ToastNotice = {}
VGA.ToastNotice.PLAN = VGA.Toast.PLAN
local colours = VGA.COLOURS
local WIDTH = 360
local PICTURE = 26
local PAD = 12
local GROUND = { 0.039, 0.043, 0.051 }
local TINT = 0.1
local BLACK = { 0, 0, 0 }
local CLEAR = 4

function VGA.ToastNotice.create(toast)
    local notice = { frame = CreateFrame("Frame", nil, toast) }
    notice.frame:SetAllPoints()
    notice.frame:SetFrameLevel(toast:GetFrameLevel() + 1)
    notice.face = CreateFrame("Frame", nil, notice.frame)
    notice.face:SetAllPoints()
    notice.face:SetFrameLevel(toast:GetFrameLevel() + 2)
    notice.outline_place = CreateFrame("Frame", nil, notice.frame)
    notice.edge_place = CreateFrame("Frame", nil, notice.frame)
    notice.outline = VGA.Ring.create(notice.frame, { layer = "BACKGROUND", level = 0, around = notice.outline_place })
    notice.edge = VGA.Ring.create(notice.frame, { layer = "BACKGROUND", level = 1, around = notice.edge_place })
    notice.ground = VGA.Surface.create(notice.frame, { layer = "BACKGROUND", level = 2 })
    notice.tint = VGA.Surface.create(notice.frame, { layer = "BACKGROUND", level = 3 })
    notice.ornaments = VGA.Ornaments.create(notice.frame)
    notice.picture = notice.face:CreateTexture(nil, "ARTWORK")
    notice.head = VGA.Text.create(notice.face, { kind = "caption", colour = colours.gold })
    notice.line = VGA.Text.create(notice.face, { kind = "body", colour = colours.ink })
    notice.second = VGA.Text.create(notice.face, { kind = "small", colour = colours.quiet })
    notice.head:SetWordWrap(false)
    notice.line:SetWordWrap(true)
    notice.second:SetWordWrap(true)
    notice.tick = VGA.Tick.create(notice.face)
    notice.corner = VGA.Corner.create(notice.frame)
    notice.corner:EnableMouse(false)
    return notice
end

local function update_line(text, kind, words, across)
    VGA.Text.update(text, { kind = kind, across = across, width = 0, words = words or "", shown = words and true or false })
end

local function update_ring_place(place, toast, out)
    local away = VGA.Scale.read_whole_pixels(out, toast)
    place:ClearAllPoints()
    place:SetPoint("TOPLEFT", toast, "TOPLEFT", -away, away)
    place:SetPoint("BOTTOMRIGHT", toast, "BOTTOMRIGHT", away, -away)
end

local function update_frame(notice, toast, rim)
    local radius = VGA.Corner.read_parallel_radius()
    update_ring_place(notice.outline_place, toast, 2)
    update_ring_place(notice.edge_place, toast, 1)
    VGA.Ring.update(notice.outline, { thickness = 1, colour = BLACK, alpha = 1, rounding = (radius + 2) or false })
    VGA.Ring.update(notice.edge, { thickness = 1, colour = rim, alpha = 1, rounding = (radius + 1) or false })
    VGA.Surface.update(notice.ground, { inset = 0, radius = radius, top = GROUND, bottom = GROUND, alpha = (VGA.Toast.read_ground()) or 1 })
    VGA.Surface.update(notice.tint, { inset = 0, radius = radius, top = rim, bottom = rim, alpha = TINT })
end

local function update_tick(notice, toast, pad)
    notice.tick:ClearAllPoints()
    notice.tick:SetPoint("RIGHT", toast, "RIGHT", -pad, 0)
    VGA.Tick.update(notice.tick, { kept = notice.plan.done and true or false })
end

local function update_words(notice, toast, left, room)
    local plan = notice.plan
    update_line(notice.head, "caption", plan.head and VGA.Text.read_capitals(plan.head) or nil, "LEFT")
    update_line(notice.line, "body", plan.line, "LEFT")
    notice.line:SetTextColor(unpack(plan.tinted and VGA.Toast.read_rim(plan.kind) or colours.ink))
    update_line(notice.second, "small", plan.second, "LEFT")
    local top, step = VGA.Scale.read_draft_size(PAD), 2
    for _, text in ipairs({ notice.head, notice.line, notice.second }) do
        if text:IsShown() then
            text:SetWidth(room)
            text:ClearAllPoints()
            text:SetPoint("TOPLEFT", toast, "TOPLEFT", left, -top)
            top = top + VGA.Text.read_height(text) + step
        end
    end
    return top - step
end

function VGA.ToastNotice.update(notice, plan)
    VGA.Plan.update_kept(notice, plan, VGA.ToastNotice.PLAN)
    local toast, kept = notice.frame:GetParent(), notice.plan
    local draft = VGA.Scale.read_draft_size
    local width, pad, picture = draft(WIDTH), draft(PAD), draft(PICTURE)
    update_frame(notice, toast, VGA.Toast.read_rim(kept.kind))
    if kept.atlas then notice.picture:SetAtlas(kept.atlas) else notice.picture:SetTexture(kept.picture or VGA.MEDIA .. "Mark") end
    notice.picture:SetSize(picture, picture)
    notice.picture:ClearAllPoints()
    notice.picture:SetPoint("LEFT", toast, "LEFT", pad, 0)
    update_tick(notice, toast, pad)
    local left = pad + picture + draft(10)
    local bottom = update_words(notice, toast, left, width - 2 * pad - picture - 2 * draft(10) - VGA.Tick.read_room())
    toast:SetSize(width, math.max(picture + 2 * pad, bottom + pad))
    VGA.Corner.update(notice.corner)
    VGA.Ornaments.update(notice.ornaments, { around = toast, shown = kept.ornate == true, colour = VGA.Toast.read_rim(kept.kind), away = CLEAR })
    notice.around = VGA.Ornaments.read_room(notice.ornaments)
end

function VGA.ToastNotice.read_room(notice)
    return notice.around or 0, notice.around or 0
end
