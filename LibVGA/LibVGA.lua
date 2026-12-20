-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's ground: the scale on one curve with one dial, the sizes, the fonts - five faces to choose, Geologica by default, Blizzard's Friz Quadrata from the game itself, in its Cyrillic file, which every client carries and which holds the Latin letters too, Exo 2, Philosopher and Fira Sans - and the colours, the register of elements and the guard that keeps a fault with its place. Every size grows and shrinks with the screen like a rem: the base is the chosen size times the screen's height over 1200 interface units, the height the owner's own screen gives, so his look stays and every other screen keeps the same proportions; a change of the game's scale or the screen lays everything anew. Every kind is kept a second time in the face's figure copy, its digits all one width - the face's own tabular digits made its default ones, since the game cannot switch a font's features (tools/figures/figures.py) -, named »figures_« and the kind, for every field of figures; Philosopher and Friz Quadrata, which have none, take Geologica's (K0789). Every frame face is kept also two pixels smaller and two larger, so an element may offer its own text size - VGA.Face.read_frame_font(kind, shift) with a shift of -2 or 2 (K0710). An element may name the size it starts at where none was chosen, VGA.Scale.create({ key, default }) - the damage meter starts small (K0732, K1160). A text's width and height are read plainly where the game gives them, and where it gives a secret value - on regions laid in an item tooltip - measured again on a hidden FontString on UIParent with the same font and words (VGA.Text.read_width, VGA.Text.read_height, K0758); events heard one by one, an event the game does not know kept as a fault and never stopping the others (VGA.Events.update, K0823); a sample's height or width in a given font on the same hidden FontString (VGA.Text.read_sample_height, K0781; VGA.Text.read_sample_width, K0817); where even the hidden one gives a secret value - words the game keeps secret, a damage meter's amounts in a fight -, the measure is 0, never a secret value, so no layout adding it up breaks (K0817). A height the game keeps secret even on the hidden FontString is read as one line of the text's font size, never 0 and never secret, so a chip, a bubble or a row keeps its room - as a quest started by an item showed, whose words' measures were secret (K0845). Events are registered only where the game knows them (C_EventUtils.IsEventValid), so one another version of the game lacks is neither registered nor written as a fault (K0913). The place toast's faces: »grand« 2.33 steps of the scale above body, 21 draft pixels (K1098; three steps, twice its size, before), and »grand_small« at step 0.31 of the scale, two thirds of the two steps it first had (K1046, K1047).

-- {K1439} {K1432} {K1422} {K1374} {K1370} {K1361} {K1359} {K1254} {K1205} {K1163} {K1160} {K1154} {K1142} {K1132} {K1129} {K1128} {K1098} {K1047} {K1046} {K1034} {K0913} {K0874} {K0845} {K0823} {K0817} {K0789} {K0758} {K0710} {K0732} {K0294} {K0295} {K0296} {K0297} {K0311} {K0325} {K0384} {K0448}

local NAME = ...
local MEDIA = "Interface\\AddOns\\" .. NAME .. "\\Media\\"
local DIALOG_FLOOR = 0.4
LibVGA = LibVGA or {}
local VGA = LibVGA
VGA.MEDIA = MEDIA
VGA.DIALOG_FLOOR = DIALOG_FLOOR
VGA.COLOURS = {
    metal_top = { 0.29, 0.31, 0.34 },
    silver = { 0.788, 0.773, 0.737 },
    metal_bottom = { 0.09, 0.10, 0.11 },
    ground = { 0.05, 0.055, 0.067 },
    group_ground = { 0.091, 0.095, 0.106 },
    map_rim = { 0.173, 0.184, 0.208 },
    head_top = { 0.165, 0.176, 0.2 },
    head_bottom = { 0.102, 0.11, 0.125 },
    line = { 0.137, 0.149, 0.173 },
    ink = { 0.914, 0.902, 0.875 },
    quiet = { 0.604, 0.588, 0.549 },
    greyed = { 0.29, 0.29, 0.29 },
    label = { 0.788, 0.773, 0.737 },
    dark_ink = { 0.102, 0.082, 0.043 },
    threat = { 0.937, 0.416, 0.29 },
    gold = { 0.894, 0.718, 0.314 },
    blue = { 0.31, 0.557, 0.91 },
    source = { 0.525, 0.725, 0.91 },
    sky = { 0.706, 0.863, 0.949 },
    area_green = { 0.553, 0.953, 0.447 },
    area_pink = { 0.98, 0.722, 0.851 },
    area_yellow = { 1, 0.918, 0.353 },
    map_sea = { 0, 0.012, 0.012 },
    gold_high = { 0.965, 0.863, 0.557 },
    gold_low = { 0.612, 0.455, 0.141 },
    orange = { 0.976, 0.565, 0.188 },
    orange_low = { 0.6, 0.29, 0.063 },
    edge = { 0.173, 0.184, 0.208 },
    thumb = { 0.482, 0.475, 0.459 },
    green = { 0.247, 0.749, 0.353 },
    parchment_gold = { 0.93, 0.79, 0.38 },
    parchment_aged = { 0.79, 0.67, 0.47 },
    parchment_ink = { 0.165, 0.118, 0.055 },
    parchment_line = { 0.431, 0.267, 0.086, 0.35 },
    parchment_green = { 0.56, 0.84, 0.61 },
    dark_green = { 0.071, 0.149, 0.059 },
    copper = { 0.722, 0.451, 0.2 },
    earth = { 0.753, 0.537, 0.247 },
    fire = { 0.878, 0.345, 0.173 },
    water = { 0.247, 0.604, 0.847 },
    air = { 0.722, 0.706, 0.941 },
    wine = { 0.639, 0.227, 0.31 },
    black = { 0, 0, 0 },
    field = { 0.031, 0.035, 0.043 },
    field_edge = { 0.18, 0.192, 0.22 },
    face_top = { 0.227, 0.239, 0.267 },
    face_bottom = { 0.118, 0.125, 0.145 },
    red = { 0.886, 0.404, 0.353 },
    pvp = { 1, 0.353, 0.29 },
    pvp_wash = { 0.9, 0.118, 0.078 },
    pvp_line = { 0.495, 0.0649, 0.0429 },
    pvp_blue = { 0.29, 0.49, 1 },
    pvp_wash_blue = { 0.078, 0.314, 0.9 },
    pvp_line_blue = { 0.043, 0.165, 0.495 },
    level_grey = { 0.5, 0.5, 0.5 },
    level_green = { 0.25, 0.75, 0.25 },
    level_light_blue = { 0.25, 0.78, 1 },
    level_blue = { 0.3, 0.6, 1 },
    level_white = { 1, 1, 1 },
    level_yellow = { 1, 0.82, 0 },
    level_orange = { 1, 0.5, 0.25 },
    level_red = { 1, 0.1, 0.1 },
    level_purple = { 0.64, 0.21, 0.93 },
    red_ink = { 0.941, 0.702, 0.667 },
    gold_ink = { 0.918, 0.831, 0.604 },
    gold_text = { 0.945, 0.812, 0.431 },
    idle = { 0.227, 0.243, 0.275 },
    frame_top = { 0.071, 0.075, 0.09 },
    frame_bottom = { 0.043, 0.047, 0.059 },
}

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(_, _, loaded)
    if loaded ~= NAME then return end
    VGA.Profiles.update_storage()
    VGA.Settings.update_defaults()
    VGA.Module.update_all()
end)

local function update_for_screen()
    if InCombatLockdown() then return end
    VGA.Module.update_all()
end

local screen = CreateFrame("Frame")
for _, name in ipairs({ "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED" }) do pcall(screen.RegisterEvent, screen, name) end
screen:SetScript("OnEvent", function() VGA.Safely.update("screen", update_for_screen) end)

