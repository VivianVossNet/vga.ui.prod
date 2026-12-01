-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's dress for an edit box (K0777, K1125): a dark ground rounded seven draft pixels inside a fine line of the same width at rest and while typed into, gold then (rule 29), one frame level beneath the box. LibVGA's own input wears it, and an edit box the game makes itself - the chat's, the debug row's - is given it by create; update lays it at the current size, and the box's gaining and losing the typing lay it by themselves.

-- {K1128} {K1125} {K1027} {K0777} {K0774} {K0740}

local VGA = LibVGA
VGA.InputSkin = {}
local colours = VGA.COLOURS
local RADIUS = 7

local function update_laid(skin)
    local line, radius = skin.box:HasFocus() and colours.gold or colours.edge, VGA.Scale.read_draft_size(RADIUS)
    VGA.Surface.update(skin.ring, { inset = -1, radius = radius + 1, top = line, bottom = line, alpha = 1 })
    VGA.Surface.update(skin.ground, { inset = 0, radius = radius, top = colours.field, bottom = colours.field, alpha = 1 })
end

local function update_typing(box)
    update_laid(box.skin)
end

function VGA.InputSkin.create(box)
    local skin = CreateFrame("Frame", nil, box)
    skin:SetAllPoints()
    skin:SetFrameLevel(math.max(box:GetFrameLevel() - 1, 0))
    skin.box = box
    skin.ring = VGA.Surface.create(skin, { layer = "BACKGROUND", level = 0 })
    skin.ground = VGA.Surface.create(skin, { layer = "BACKGROUND", level = 1 })
    box.skin = skin
    box:HookScript("OnEditFocusGained", update_typing)
    box:HookScript("OnEditFocusLost", update_typing)
    return skin
end

function VGA.InputSkin.update(skin)
    update_laid(skin)
end
