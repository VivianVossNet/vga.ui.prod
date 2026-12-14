-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's veil over one of the game's own windows that vga.ui replaces - the merchant's, the gossip, the quest window -: the game's window stays shown, so the visit, the talk or the quest stays open as the game keeps it, but it is made invisible, shrunk and laid off the screen, out of the mouse's reach; unveiled it takes back its look and lets the game place it again. Hiding the game's window instead would end the visit (K0832). Closing ours ends the visit through VGA.GameVeil.update_ended: the game's own close where the client has it, and the game's window hidden in any case, before its veil is lifted - so the game's window never shows when ours is closed, on a client whose close is named otherwise or missing (K0890). A window of the game whose one part must stay the player's - the trade's gold field, which the game forbids every addon to set (K1388) - is veiled with that part kept (plan.kept): every other part of it is made clear where it stands and, with all it holds, taken out of the mouse's reach, its alpha and its mouse remembered on the part; the window keeps its size and its place for its user to lay, and unveiled each part takes back what it had (K1389).

-- {K1389} {K1198} {K1163} {K1154} {K0890} {K0832} {K0645}

local VGA = LibVGA
VGA.GameVeil = {}
local OFF_SCREEN = 4000

local function read_children(part)
    if not part.GetChildren then return {} end
    return { part:GetChildren() }
end

local function update_part_reach(part)
    if not part.EnableMouse then return end
    part.vga_mouse = not part.IsMouseEnabled or part:IsMouseEnabled() == true
    pcall(part.EnableMouse, part, false)
    for _, child in ipairs(read_children(part)) do update_part_reach(child) end
end

local function update_part_cleared(part, cleared, frame)
    local ok, alpha = pcall(part.GetAlpha, part)
    if not (ok and pcall(part.SetAlpha, part, 0)) then return end
    part.vga_alpha = alpha
    cleared[#cleared + 1] = part
    if frame then update_part_reach(part) end
end

local function update_part_reach_back(part)
    if part.vga_mouse == nil then return end
    pcall(part.EnableMouse, part, part.vga_mouse)
    part.vga_mouse = nil
    for _, child in ipairs(read_children(part)) do update_part_reach_back(child) end
end

local function update_part_back(part)
    pcall(part.SetAlpha, part, part.vga_alpha or 1)
    update_part_reach_back(part)
end

local function update_kept_veil(frame, veiled)
    for _, part in ipairs(frame.vga_cleared or {}) do update_part_back(part) end
    frame.vga_cleared = nil
    if not veiled then return end
    local cleared, kept = {}, frame.vga_kept
    for _, part in ipairs({ frame:GetRegions() }) do update_part_cleared(part, cleared, false) end
    for _, part in ipairs(read_children(frame)) do
        if part ~= kept then update_part_cleared(part, cleared, true) end
    end
    frame.vga_cleared = cleared
    if frame.EnableMouse and not InCombatLockdown() then frame:EnableMouse(false) end
end

local function update_veiled(frame, veiled)
    if not frame then return end
    if frame.vga_kept or frame.vga_cleared then
        update_kept_veil(frame, veiled)
        if veiled then return end
    end
    frame:SetAlpha(veiled and 0 or 1)
    frame:SetScale(veiled and 0.01 or 1)
    if frame.EnableMouse and not InCombatLockdown() then frame:EnableMouse(not veiled) end
    if not veiled then
        if UpdateUIPanelPositions then UpdateUIPanelPositions(frame) end
        return
    end
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", UIParent, "BOTTOMRIGHT", OFF_SCREEN, -OFF_SCREEN)
end

local function update_kept(frame, kept)
    frame.vga_kept = kept or nil
end

VGA.GameVeil.PLAN = {
    { "kept", "frame|false", update_kept },
    { "veiled", "boolean", update_veiled },
    { "close", "function" },
}

function VGA.GameVeil.update(frame, plan)
    VGA.Plan.update(frame, plan, VGA.GameVeil.PLAN)
end

function VGA.GameVeil.update_ended(frame, plan)
    local close = plan and plan.close
    if close then close() end
    if frame and frame:IsShown() then
        if HideUIPanel then HideUIPanel(frame) end
        frame:Hide()
    end
    VGA.GameVeil.update(frame, { veiled = false })
end
