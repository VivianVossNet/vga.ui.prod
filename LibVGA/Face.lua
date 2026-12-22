-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's faces (K0296, K0297, K0311, K1121): five faces to choose, Geologica by default, Blizzard's Friz Quadrata from the game itself in its Cyrillic file, which every client carries and which holds the Latin letters too, Exo 2, Philosopher and Fira Sans; of the chosen face one font object for every kind of text - tiny, small, body, bold, title, grand, grand_small, caption, figure, figure_dark, number, number_light, mark - a step above figure with a thick outline, a slot's question mark over the item's picture (K1591) -, count - the game's own narrow Arial at the same step and outline, a slot's count, its figures narrower at the same height (K1596) -, map_name and map_small - the map's names, 17 and 15.5 draft pixels (K1444), always in the game's Friz Quadrata whatever face is chosen, with a fine dark rim and a soft shadow (K1471), and map_ribbon and map_engraved, the letters on a map ribbon - gold on a dark shadow, and engraved with a light edge beneath (K1470, K1473) - and map_level, a zone's levels at 12.5 (K1451),, each at its step of the scale and never smaller than 9, and the same kinds with the face's figures (figures_), and for frames standing open on the world (open_) with an outline where their ground is under a half, a step less or more (read_frame_font). The fonts are made anew whenever the scale or the face changes (update).

-- {K1596} {K1591} {K1471} {K1451} {K1444} {K1132} {K1121} {K1098} {K1047} {K1046} {K0789} {K0325} {K0311} {K0297} {K0296}

local VGA = LibVGA
VGA.Face = {}
local NAME = ...
local FONTS = "Interface\\AddOns\\" .. NAME .. "\\Fonts\\"
local SMALLEST_TEXT = 9
local SHIFTS = { [-2] = "_less", [2] = "_more" }
local FACES = {
    geologica = { "Geologica", FONTS .. "Geologica-Regular.ttf", FONTS .. "Geologica-Medium.ttf", FONTS .. "GeologicaFigures-Regular.ttf", FONTS .. "GeologicaFigures-Medium.ttf" },
    friz = { "Friz Quadrata", "Fonts\\FRIZQT___CYR.TTF", "Fonts\\FRIZQT___CYR.TTF" },
    exo = { "Exo 2", FONTS .. "Exo2-Regular.ttf", FONTS .. "Exo2-Medium.ttf", FONTS .. "Exo2Figures-Regular.ttf", FONTS .. "Exo2Figures-Medium.ttf" },
    philosopher = { "Philosopher", FONTS .. "Philosopher-Regular.ttf", FONTS .. "Philosopher-Bold.ttf" },
    fira = { "Fira Sans", FONTS .. "FiraSans-Regular.ttf", FONTS .. "FiraSans-Medium.ttf", FONTS .. "FiraSansFigures-Regular.ttf", FONTS .. "FiraSansFigures-Medium.ttf" },
}

local MAP_FACE = FACES.friz[3]
local COUNT_FACE = "Fonts\\ARIALN.TTF"
local MAP_SHADOW = { 0.65, 1, -2 }
local RIBBON_SHADOW = { 0.8, 0, -1 }
local ENGRAVED_SHADOW = { 0.7, 0, -1, 1, 0.95, 0.78 }
local fonts = {}

function VGA.Face.read_font(kind)
    return fonts[kind]
end

function VGA.Face.read_frame_font(kind, shift)
    local suffix = shift and SHIFTS[shift] or ""
    return fonts["open_" .. kind .. suffix] or fonts["open_" .. kind]
end

function VGA.Face.read_face(key)
    local face = FACES[key or VGA.Settings.read("face")] or FACES.geologica
    return face[1], face[2] or FACES.geologica[2], face[3] or FACES.geologica[3]
end

function VGA.Face.read_figure_face()
    local face = FACES[VGA.Settings.read("face")] or FACES.geologica
    return face[4] or FACES.geologica[4], face[5] or FACES.geologica[5]
end

local function update_font(name, shape, edge, shift)
    fonts[name] = fonts[name] or CreateFont("LibVGAFont_" .. name)
    fonts[name]:SetFont(shape[1], math.max(SMALLEST_TEXT, VGA.Scale.read_size(shape[2]) + (shift or 0)), edge)
    fonts[name]:SetTextColor(unpack(shape[4] or VGA.COLOURS.ink))
    local shadow = shape[5]
    fonts[name]:SetShadowColor(shadow and shadow[4] or 0, shadow and shadow[5] or 0, shadow and shadow[6] or 0, shadow and shadow[1] or (edge == "" and shape[4] == nil or name == "number_light") and 0.8 or 0)
    fonts[name]:SetShadowOffset(shadow and shadow[2] or 0, shadow and shadow[3] or -1)
end

local function read_shapes(plain, medium)
    return {
        tiny = { plain, -2 },
        small = { plain, -1 },
        body = { plain, 0 },
        bold = { medium, 0 },
        title = { medium, 1 },
        grand = { medium, 2.33 },
        grand_small = { plain, 0.31 },
        caption = { medium, -1 },
        figure = { medium, -1, "OUTLINE" },
        figure_dark = { medium, -1, "", VGA.COLOURS.dark_ink },
        number = { medium, 1, "THICKOUTLINE" },
        mark = { medium, 0, "THICKOUTLINE" },
        count = { COUNT_FACE, 0, "THICKOUTLINE" },
        number_light = { medium, 1, "OUTLINE" },
        map_name = { MAP_FACE, 1.12, "OUTLINE", nil, MAP_SHADOW },
        map_small = { MAP_FACE, 0.73, "OUTLINE", nil, MAP_SHADOW },
        map_ribbon = { MAP_FACE, 1.12, "", nil, RIBBON_SHADOW },
        map_engraved = { MAP_FACE, -0.16, "", nil, ENGRAVED_SHADOW },
        map_level = { medium, -0.16 },
    }
end

local function update_shapes(shapes, prefix)
    local open = VGA.Settings.read_ground() < 0.5
    for name, shape in pairs(shapes) do
        local kind = prefix .. name
        update_font(kind, shape, shape[3] or "")
        update_font("open_" .. kind, shape, shape[3] or (open and "OUTLINE" or ""))
        for shift, suffix in pairs(SHIFTS) do update_font("open_" .. kind .. suffix, shape, shape[3] or (open and "OUTLINE" or ""), shift) end
    end
end

function VGA.Face.update()
    local _, plain, medium = VGA.Face.read_face()
    update_shapes(read_shapes(plain, medium), "")
    update_shapes(read_shapes(VGA.Face.read_figure_face()), "figures_")
end

VGA.Face.update()
