-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the one way the game's own yellow lines in the screen's middle are silenced where a toast of ours tells the same (K1038, K1058): for a kind of LibVGA's toast and the game's message types of it, the types are switched off by the game's own UIErrorsFrame:SetMessageTypeEnabled while the kind is on in the tab »Hinweise«, and on again the moment it is switched off (VGA.Toast.write_notice, hooked). The quest progress lines (vga.ui/Questprogress.lua), the discovery lines (vga.ui/Discoverytoast.lua) and the completed trade (vga.ui/Tradetoast.lua, K1081) use it. It is the exception of manual/16 R1.3, on trial (R1.7): one taint through UIErrorsFrame in the taint log and it comes out. A type the game lacks is passed over.

-- {K1081} {K1058} {K1038}

local _, addon = ...
local VGA = LibVGA
local lines = {}
local kept = {}

local function update_kind(kind)
    local shown = not VGA.Toast.read_notice_on(kind)
    if kept[kind] == shown or not (UIErrorsFrame and UIErrorsFrame.SetMessageTypeEnabled) then return end
    kept[kind] = shown
    for _, name in ipairs(lines[kind]) do
        if _G[name] then UIErrorsFrame:SetMessageTypeEnabled(_G[name], shown) end
    end
end

function addon.update_game_lines(kind, names)
    lines[kind] = names
    update_kind(kind)
end

local function update_changed(kind)
    if lines[kind] then update_kind(kind) end
end

hooksecurefunc(VGA.Toast, "write_notice", function(kind) VGA.Safely.update("game lines", update_changed, kind) end)
