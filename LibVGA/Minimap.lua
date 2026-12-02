-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: The VGA button on the minimap's rim, as manual/view/vga-probe.html draws .mapc .btn: a small badge as the code forges show them: the original VGA mark at its left, then a label in the dark ground of our widgets with »VGA.RUN« small in white, its corners slightly rounded, where the minimap of vga.ui asks for it, or else on the round rim at the lower right; a click opens the settings for every frame; a red counter at its upper right counts the errors and blocked actions the debug log gathered and nobody has seen, and a click on the counter alone opens the debug console (K0919).

-- {K1184} {K1163} {K1154} {K0919} {K0331} {K0421} {K0424} {K0427} {K0429} {K0431} {K0432}

local VGA = LibVGA
local WHITE = { 1, 1, 1 }
local GREY_HIGH = VGA.COLOURS.frame_top
local GREY_LOW = VGA.COLOURS.frame_bottom
local RADIUS = 3
local ANGLE = math.rad(-35)
local COUNTER = 18
local RED = VGA.COLOURS.red
local update_counter

local function render_tip(button)
    GameTooltip:SetOwner(button, "ANCHOR_LEFT")
    GameTooltip:SetText("vga.ui · " .. VGA.TEXTS.settings)
    GameTooltip:Show()
end

local function delete_tip()
    GameTooltip:Hide()
end

local function render_settings_safely()
    VGA.Safely.update("minimap", VGA.SettingsWindow.render)
end

local function render_console_safely()
    if VGA.Maintainer.check_on() then VGA.Safely.update("debug console", VGA.DebugWindow.render) end
end

local function create_counter(button)
    local counter = CreateFrame("Button", nil, button)
    counter:SetFrameLevel(button:GetFrameLevel() + 2)
    counter.ground = VGA.Surface.create(counter, { layer = "BACKGROUND", level = 0 })
    counter.figure = VGA.Text.create(counter, { kind = "caption", colour = WHITE })
    counter:SetScript("OnClick", render_console_safely)
    counter:Hide()
    return counter
end

local function create_button()
    local button = CreateFrame("Button", "LibVGAMinimapButton", Minimap)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    button.mark = button:CreateTexture(nil, "ARTWORK")
    button.mark:SetTexture(VGA.MEDIA .. "Mark")
    button.tag = VGA.Surface.create(button, { layer = "BACKGROUND", level = 0 })
    button.name = VGA.Text.create(button, { kind = "caption", colour = WHITE })
    button.name:SetText("VGA.RUN")
    button:SetScript("OnClick", render_settings_safely)
    button:SetScript("OnEnter", render_tip)
    button:SetScript("OnLeave", delete_tip)
    button.counter = create_counter(button)
    return button
end

local button

local function update_place(width, height)
    button:ClearAllPoints()
    if VGA.read_minimap_anchor then
        button:SetPoint(VGA.read_minimap_anchor())
        return
    end
    local reach = Minimap:GetWidth() / 2
    button:SetPoint("CENTER", Minimap, "CENTER", reach * math.cos(ANGLE) + (width - height) / 2, reach * math.sin(ANGLE))
end

function update_counter()
    local counter, unseen = button.counter, VGA.Maintainer.check_on() and VGA.Debug.read_unseen() or 0
    counter:SetShown(unseen > 0)
    if unseen == 0 then return end
    local high = VGA.Scale.read_draft_size(COUNTER)
    counter.figure:SetFontObject(VGA.Face.read_font("caption"))
    counter.figure:SetText(unseen)
    counter:SetSize(math.max(high, math.ceil(counter.figure:GetStringWidth()) + high / 2), high)
    VGA.Surface.update(counter.ground, { inset = 0, radius = high / 2, top = RED, bottom = RED, alpha = 1 })
    counter.figure:SetPoint("CENTER")
    counter:ClearAllPoints()
    counter:SetPoint("CENTER", button, "TOPRIGHT", high / 3, 0)
end

local function update_button()
    local size, pad = VGA.Scale.read_size(1), VGA.Scale.read_size(-5)
    button.name:SetFontObject(VGA.Face.read_font("caption"))
    local tag = math.ceil(button.name:GetStringWidth()) + 2 * pad
    button:SetSize(size + tag, size)
    update_place(size + tag, size)
    button.mark:SetSize(size, size)
    button.mark:ClearAllPoints()
    button.mark:SetPoint("LEFT")
    VGA.Surface.update(button.tag, { inset = 0, radius = RADIUS, top = GREY_HIGH, bottom = GREY_LOW, alpha = 1 })
    button.name:ClearAllPoints()
    button.name:SetPoint("CENTER", button, "LEFT", size + tag / 2, 0)
    update_counter()
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function()
    if not Minimap then return end
    button = create_button()
    VGA.Module.create({ key = "minimap", update = update_button })
    if VGA.DebugListener.create then VGA.DebugListener.create(update_counter) end
    VGA.Safely.update("minimap", update_button)
end)
