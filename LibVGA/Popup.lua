-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's pop-up menu as manual/view/vga-settings-apple.html draws it (K0565), in the way of macOS: a button on a dark rounded ground with the chosen value's word and a small chevron; a click opens beneath it a menu on the dialog's ground, its values in sections under small quiet headings in capitals, the chosen one in gold on a faint ground, the elite's gold chevron turned to the left beside it at the right, pointing at it, the entries with room before and after them (K0571); a click on a value takes it and closes the menu, a click anywhere else closes it unchanged; the menu hangs from the screen, not from the dialog, which clips what reaches past it, so its entries always take the mouse, and it closes when its button hides (K0572). Its sections may be given anew while it stands, as the damage meter's recent fights change (K0721).

-- {K1142} {K1129} {K1128} {K1125} {K0794} {K0565} {K0571} {K0572} {K0721}

local VGA = LibVGA
VGA.Popup = {}
VGA.Popup.IN_ROW = "fit"
local colours = VGA.COLOURS
local WHITE = { 1, 1, 1 }
local MENU = { 0.102, 0.11, 0.129 }
local CHEVRON_TOP, CHEVRON_FOOT = 0.25, 0.75

local function read_label(popup, value)
    for _, section in ipairs(popup.sections) do
        for _, item in ipairs(section.items) do
            if item[1] == value then return item[2] end
        end
    end
    return ""
end

local function update_closed(popup)
    popup.menu:Hide()
    popup.catcher:Hide()
end

local function render_item(item)
    local popup = item.popup
    popup.value = item.value
    update_closed(popup)
    VGA.Popup.update(popup)
    if popup.on_choose then popup.on_choose(popup, item.value) end
    VGA.Tick.render({ control = popup })
end

local function create_item(popup)
    local item = CreateFrame("Button", nil, popup.menu)
    item.popup = popup
    item.ground = VGA.Surface.create(item, { layer = "BACKGROUND", level = 0 })
    item.tick = item:CreateTexture(nil, "ARTWORK")
    item.tick:SetTexture(VGA.MEDIA .. "Chevron")
    item.tick:SetRotation(math.pi / 2)
    item.tick:SetVertexColor(colours.gold[1], colours.gold[2], colours.gold[3], 1)
    item.text = VGA.Text.create(item, { kind = "small", colour = colours.ink })
    item:SetScript("OnClick", render_item)
    return item
end

local function read_widest(popup)
    local widest, font = 0, VGA.Face.read_font("caption")
    for _, made in ipairs(popup.made) do
        for _, item in ipairs(made.items) do widest = math.max(widest, math.ceil(VGA.Text.read_sample_width(font, item.text:GetText() or ""))) end
    end
    return widest
end

local function update_menu_heading(popup, heading, top, pad)
    heading:SetFontObject(VGA.Face.read_font("caption"))
    heading:ClearAllPoints()
    heading:SetPoint("TOPLEFT", popup.menu, "TOPLEFT", 2 * pad, -top - pad)
    return top + pad + math.ceil(heading:GetStringHeight()) + pad / 2
end

local function update_menu_item(popup, item, top, width, sizes)
    local on = item.value == popup.value
    local ink = on and colours.gold or colours.ink
    item:ClearAllPoints()
    item:SetPoint("TOPLEFT", popup.menu, "TOPLEFT", sizes.pad, -top)
    item:SetSize(width - 2 * sizes.pad, sizes.height)
    VGA.Surface.update(item.ground, { inset = 0, radius = VGA.Scale.read_size(-6), top = WHITE, bottom = WHITE, alpha = on and 0.06 or 0 })
    item.tick:SetShown(on)
    item.tick:SetSize(sizes.mark, sizes.mark)
    item.tick:ClearAllPoints()
    item.tick:SetPoint("RIGHT", item, "RIGHT", -sizes.inner, 0)
    item.text:SetFontObject(VGA.Face.read_font(on and "caption" or "small"))
    item.text:SetTextColor(ink[1], ink[2], ink[3], 1)
    item.text:ClearAllPoints()
    item.text:SetPoint("LEFT", item, "LEFT", sizes.inner, 0)
    return top + sizes.height + 1
end

local function update_menu(popup)
    popup.menu:SetScale(popup:GetEffectiveScale() / UIParent:GetEffectiveScale())
    local pad, mark = VGA.Scale.read_size(-4), VGA.Scale.read_size(-4)
    local sizes = { pad = pad, height = VGA.Scale.read_size(2), mark = mark, inner = 3 * pad }
    local top, width = pad, math.max(popup:GetWidth(), read_widest(popup) + 2 * sizes.inner + mark + 3 * pad)
    for _, made in ipairs(popup.made) do
        if made.heading then top = update_menu_heading(popup, made.heading, top, pad) end
        for _, item in ipairs(made.items) do top = update_menu_item(popup, item, top, width, sizes) end
    end
    popup.menu:SetSize(width, top + pad)
    popup.menu:ClearAllPoints()
    popup.menu:SetPoint("TOPRIGHT", popup, "BOTTOMRIGHT", 0, -2)
    VGA.Surface.update(popup.menu.ground, { inset = 0, radius = VGA.Scale.read_size(-4), top = MENU, bottom = MENU, alpha = 1 })
end

local function render_opened(popup)
    if popup.menu:IsShown() then
        update_closed(popup)
        return
    end
    update_menu(popup)
    popup.catcher:Show()
    popup.menu:Show()
end

local function update_caught(catcher)
    update_closed(catcher.popup)
end

local function read_heading(popup, title)
    popup.used_headings = popup.used_headings + 1
    local heading = popup.headings[popup.used_headings] or VGA.Text.create(popup.menu, { kind = "caption", colour = colours.quiet })
    popup.headings[popup.used_headings] = heading
    VGA.Text.update(heading, { words = VGA.Text.read_capitals(title), shown = true })
    return heading
end

local function read_item(popup, entry)
    popup.used_items = popup.used_items + 1
    local item = popup.items[popup.used_items] or create_item(popup)
    popup.items[popup.used_items] = item
    item.value = entry[1]
    item.text:SetText(entry[2])
    item:Show()
    return item
end

local function update_unused(popup)
    for index = popup.used_headings + 1, #popup.headings do popup.headings[index]:Hide() end
    for index = popup.used_items + 1, #popup.items do popup.items[index]:Hide() end
end

local function update_sections(popup, sections)
    popup.sections, popup.made, popup.used_headings, popup.used_items = sections, {}, 0, 0
    for index, section in ipairs(sections) do
        local made = { items = {} }
        if section.title then made.heading = read_heading(popup, section.title) end
        for _, entry in ipairs(section.items) do made.items[#made.items + 1] = read_item(popup, entry) end
        popup.made[index] = made
    end
    update_unused(popup)
end

local function update_value(popup, value)
    popup.value = value
end

VGA.Popup.PLAN = {
    { "on_choose", "function" },
    { "sections", "table", update_sections },
    { "value", "any", update_value },
}

function VGA.Popup.create(parent, plan)
    local popup = CreateFrame("Button", nil, parent)
    popup.popup, popup.on_choose, popup.headings, popup.items = true, plan.on_choose, {}, {}
    popup.ground = VGA.Surface.create(popup, { layer = "BACKGROUND", level = 0 })
    popup.text = VGA.Text.create(popup, { kind = "small", colour = colours.ink })
    popup.chevron = popup:CreateTexture(nil, "ARTWORK")
    popup.chevron:SetTexture(VGA.MEDIA .. "NaviChevron")
    popup.chevron:SetTexCoord(0, 1, CHEVRON_TOP, CHEVRON_FOOT)
    popup.chevron:SetRotation(math.pi)
    popup.catcher = CreateFrame("Button", nil, UIParent)
    popup.catcher:SetAllPoints(UIParent)
    popup.catcher:SetFrameStrata("FULLSCREEN")
    popup.catcher.popup = popup
    popup.catcher:SetScript("OnClick", update_caught)
    popup.catcher:Hide()
    popup.menu = CreateFrame("Frame", nil, UIParent)
    popup.menu:SetFrameStrata("FULLSCREEN_DIALOG")
    popup.menu:SetToplevel(true)
    popup.menu:EnableMouse(true)
    popup.menu.ground = VGA.Surface.create(popup.menu, { layer = "BACKGROUND", level = 0 })
    popup.menu:Hide()
    VGA.Plan.update(popup, plan, VGA.Popup.PLAN)
    popup:SetScript("OnClick", render_opened)
    popup:SetScript("OnHide", update_closed)
    return popup
end

function VGA.Popup.read_width(popup)
    return read_widest(popup) + 3 * VGA.Scale.read_size(-4) + VGA.Scale.read_size(-2)
end

function VGA.Popup.update(popup, plan)
    VGA.Plan.update(popup, plan, VGA.Popup.PLAN)
    local pad, height, chevron = VGA.Scale.read_size(-4), VGA.Scale.read_size(2), VGA.Scale.read_size(-4)
    popup:SetSize(VGA.Popup.read_width(popup), height)
    VGA.Surface.update(popup.ground, { inset = 0, radius = VGA.Scale.read_size(-4), top = colours.field, bottom = colours.field, alpha = 1 })
    popup.text:SetFontObject(VGA.Face.read_font("small"))
    popup.text:SetText(read_label(popup, popup.value))
    popup.text:ClearAllPoints()
    popup.text:SetPoint("LEFT", popup, "LEFT", pad * 2, 0)
    popup.chevron:SetSize(chevron, math.floor(chevron / 2 + 0.5))
    popup.chevron:SetVertexColor(colours.quiet[1], colours.quiet[2], colours.quiet[3], 1)
    popup.chevron:ClearAllPoints()
    popup.chevron:SetPoint("RIGHT", popup, "RIGHT", -pad * 2, 0)
end
