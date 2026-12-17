-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's sign (K0857): the vaulted metal signs the talk with a figure carries, every one in gold and in silver - gold for what can be used now, silver for what runs, as the game colours its signs (K0854) -, the exclamation mark in orange too, for the bags' item that starts a quest (K0851); the »!« and »?« in a sky blue too, as light as their gold, for a quest that can be done again - repeatable, daily or weekly -, as the game draws it blue (manual/view/vga-quest-blue.html A, K1385); the quest signs' gold, »!« and »?«, a golden yellow apart from the merchants' gold (tools/questmark/questgold.py, K1060): offer »!«, question »?«, coins, book, gryphon, hearthstone, temple, chat, anvil. Each is a picture of LibVGA's media, Media/Sign/<Name><Colour>.tga, made by tools/questmark/talksigns.py from the owner's pictures by Grok (K0852, K0853); VGA.Sign.read_picture gives its name for any place that lays a picture - an item row's icon, a sidebar's entry -, and the sign object lays it on its own, 20 draft pixels square by default, its word as its tooltip, a click on it its owner's (create_sign, update_sign; before in the item row, K0855). The pictures are of the painted set the owner chose for the map, made by tools/mapsigns (K1440). Since K1474 the hearthstone is always the bright one with its blue swirl as drawn, in any colour asked - never gold or silver.

-- {K1474} {K1440} {K1385} {K1198} {K1142} {K1060} {K0857} {K0855} {K0854} {K0853} {K0852} {K0851}

local VGA = LibVGA
VGA.Sign = {}
local NAMES = { offer = "Offer", question = "Question", coins = "Coins", book = "Book", gryphon = "Gryphon", hearthstone = "Hearthstone", temple = "Temple", chat = "Chat", anvil = "Anvil" }
local COLOURS = { gold = "Gold", silver = "Silver", orange = "Orange", blue = "Blue" }
local AS_DRAWN = { hearthstone = true }
local SIZE = 20

function VGA.Sign.read_picture(name, colour)
    if AS_DRAWN[name] then return "Sign\\" .. NAMES[name] end
    return "Sign\\" .. NAMES[name] .. COLOURS[colour or "gold"]
end

local function render_sign_tip(sign)
    if not sign.word then return end
    GameTooltip:SetOwner(sign, "ANCHOR_RIGHT")
    GameTooltip:SetText(sign.word)
    GameTooltip:Show()
end

local function render_sign_left()
    GameTooltip:Hide()
end

local function render_sign_clicked(sign)
    if sign.on_click then sign.on_click(sign) end
end

VGA.Sign.PLAN = {
    { "on_click", "function" },
    { "name", "string" },
    { "colour", "string|false" },
    { "word", "string|false" },
    { "size", "number" },
}

function VGA.Sign.create(parent, plan)
    local sign = CreateFrame("Frame", nil, parent)
    sign.on_click = plan and plan.on_click
    sign.picture = sign:CreateTexture(nil, "ARTWORK")
    sign.picture:SetAllPoints()
    sign:EnableMouse(true)
    sign:SetScript("OnEnter", render_sign_tip)
    sign:SetScript("OnLeave", render_sign_left)
    sign:SetScript("OnMouseUp", render_sign_clicked)
    return sign
end

function VGA.Sign.update(sign, plan)
    VGA.Plan.update_kept(sign, plan, VGA.Sign.PLAN)
    local name, colour, word, size = sign.plan.name, sign.plan.colour, sign.plan.word, sign.plan.size
    if not name then return end
    local side = VGA.Scale.read_draft_size(size or SIZE)
    sign.picture:SetTexture(VGA.MEDIA .. VGA.Sign.read_picture(name, colour))
    sign.word = word or nil
    sign:SetSize(side, side)
end
