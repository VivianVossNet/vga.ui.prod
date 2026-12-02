-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's tooltip skin, as the accepted template draws .vt-tip (manual/view/vga-template.css, K0340) and the catalogue names it (K0775): a game tooltip's own frame hidden, a rounded dark ground at a fixed 0.95 inside a black line and a grey rim, the small gold corner; embedded tooltips left as they are; a tooltip laid bare inside a window of ours - the fixed item tooltip's lines - without any frame or corner (K0756), each piece of the skin's surfaces hidden on its own (K0758). Moved here from vga.ui's Tooltips.lua, which only hooks the game's tooltips to it (K0795).

-- {K1198} {K1163} {K1152} {K1151} {K0795} {K0340} {K0756} {K0758} {K0775}

local VGA = LibVGA
VGA.Tooltip = {}
local colours = VGA.COLOURS
local TIP_GROUND = 0.95
local GROUND_TOP = VGA.COLOURS.frame_top
local GROUND_BOTTOM = VGA.COLOURS.frame_bottom
local BLACK = { 0, 0, 0 }
local skins = setmetatable({}, { __mode = "k" })

local function create_skin(tip)
    local skin = {
        rim = VGA.Surface.create(tip, { layer = "BACKGROUND", level = -8 }),
        line = VGA.Surface.create(tip, { layer = "BACKGROUND", level = -7 }),
        ground = VGA.Surface.create(tip, { layer = "BACKGROUND", level = -6 }),
        corner = tip:CreateTexture(nil, "OVERLAY"),
    }
    skin.corner:SetTexture(VGA.MEDIA .. "GoldCornerSmall")
    skin.corner:SetVertexColor(unpack(colours.gold))
    skins[tip] = skin
    return skin
end

local function update_bare(tip)
    tip.vga_bare = true
    if type(tip.NineSlice) == "table" then tip.NineSlice:SetAlpha(0) end
    local skin = skins[tip]
    if not skin then return end
    for _, part in pairs(skin) do
        if part.pieces then
            for _, piece in pairs(part.pieces) do piece:Hide() end
        else
            part:Hide()
        end
    end
end

function VGA.Tooltip.check_skinned(tip)
    local skin = skins[tip]
    return skin ~= nil and (skin.corner:IsShown() or skin.ground.pieces.MIDDLE:IsShown())
end

local function update_skin(tip, embedded)
    if tip.vga_bare then return update_bare(tip) end
    if embedded or tip.IsEmbedded or not tip.NineSlice then return end
    local skin = skins[tip] or create_skin(tip)
    tip.NineSlice:SetAlpha(0)
    local radius = VGA.Scale.read_size(-2)
    VGA.Surface.update(skin.rim, { inset = -2, radius = radius + 2, top = colours.edge, bottom = colours.edge, alpha = TIP_GROUND })
    VGA.Surface.update(skin.line, { inset = -1, radius = radius + 1, top = BLACK, bottom = BLACK, alpha = TIP_GROUND })
    VGA.Surface.update(skin.ground, { inset = 0, radius = radius, top = GROUND_TOP, bottom = GROUND_BOTTOM, alpha = TIP_GROUND })
    local corner = VGA.Scale.read_size(0)
    skin.corner:SetSize(corner, corner)
    skin.corner:ClearAllPoints()
    skin.corner:SetPoint("TOPRIGHT", tip, "TOPRIGHT", -VGA.Scale.read_size(-6), -VGA.Scale.read_size(-6))
end

local function update_bare_kept(tip, bare)
    tip.vga_bare = bare or nil
end

VGA.Tooltip.PLAN = {
    { "bare", "boolean", update_bare_kept },
    { "embedded", "boolean", update_skin },
}

function VGA.Tooltip.update(tip, plan)
    VGA.Plan.update(tip, plan, VGA.Tooltip.PLAN)
end
