-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui in the game's own settings, under AddOns: a page with a short line and the gold »vga.ui-Einstellungen öffnen …«, which closes the game's settings and opens ours.

-- {K1154} {K0431}

local VGA = LibVGA
local panel

local function render_ours()
    if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
    if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then HideUIPanel(InterfaceOptionsFrame) end
    VGA.SettingsWindow.render()
end

local function render_ours_safely()
    VGA.Safely.update("game panel", render_ours)
end

local function update_panel()
    local pad = VGA.Scale.read_size(2)
    panel.title:SetFontObject(VGA.Face.read_font("title"))
    panel.title:ClearAllPoints()
    panel.title:SetPoint("TOPLEFT", panel, "TOPLEFT", pad, -pad)
    panel.line:SetFontObject(VGA.Face.read_font("body"))
    panel.line:ClearAllPoints()
    panel.line:SetPoint("TOPLEFT", panel.title, "BOTTOMLEFT", 0, -VGA.Scale.read_size(-2))
    VGA.Button.update(panel.open)
    panel.open:ClearAllPoints()
    panel.open:SetPoint("TOPLEFT", panel.line, "BOTTOMLEFT", 0, -pad)
end

local function update_panel_safely()
    VGA.Safely.update("game panel", update_panel)
end

local function create_panel()
    local texts = VGA.TEXTS
    panel = CreateFrame("Frame")
    panel.name = "vga.ui"
    panel.title = VGA.Text.create(panel, { kind = "title", colour = VGA.COLOURS.gold })
    panel.title:SetText("vga.ui")
    panel.line = VGA.Text.create(panel, { kind = "body", colour = VGA.COLOURS.ink })
    panel.line:SetText(texts.panel_line)
    panel.open = VGA.Button.create(panel, { words = texts.open_settings, kind = "gold", on_click = render_ours_safely })
    panel:SetScript("OnShow", update_panel_safely)
    update_panel()
    if Settings and Settings.RegisterCanvasLayoutCategory then
        Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(panel, panel.name))
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function() VGA.Safely.update("game panel", create_panel) end)
