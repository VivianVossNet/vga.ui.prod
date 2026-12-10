-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's own action bars as manual/view/vga-mainbar.html draws them, each key edged as the bags' slots - three pixels with gently rounded corners in the slot's grey, laid over the icon: eight bars of twelve protected keys of our own, on Blizzard's own pages - the main bar on the player's action slots, turning its page with stance, form, vehicle and override as Blizzard's does - a stance's or stealth's page only while the player's own page is the first, so sub-bar B can be chosen in any stance (K0534) -, the second on page 6, the third on 5, the fourth and fifth on 3 and 4, Blizzard's right bars, the sixth to eighth on 13 to 15 -, bound to the player's own keys, each shown or hidden as the settings say, bars 4 to 8 at first as the player had them in Blizzard's settings; two rows by default, the second and third bar side by side above the main bar, the second at the left, the upper row always centred on the screen's middle as the lower row is, whatever the lower row's parts weigh (K0535), or all in one row, as the settings' »Leisten« page says, the bottom row centred on the screen whole; in one row two or three bars as the settings say, three by default, in two rows always three; the whole element - bars, game menu, bag bar and gryphons - scaled down as far as needed for the gryphons' outer ends to fit the screen's width, in steps that keep a key whole screen pixels wide (K0562), the widget itself never scaled but drawn around them at whole pixels, so its pieces show no seams; the game menu and the bag bar beside them; behind them one widget in the tooltip's look with its gold corner, the experience bar of Experience.lua between the rows; the keys dressed as the draft's .key; the game's own gryphons drawn at both ends, each end figure - the gryphon, dragon, wolf or bear - backed by its own shape three times over in near black, so nothing shows through where its picture is faint (K0561). Dragon, wolf, bear, lion, raptor and kneeling knight are painted after the gryphon - hewn statues in its dark brown, its light and its soft outline, their seam fading outward - and stand in exactly its box, as wide and high, overlapping the bar as it does (K0568, K0569). Bars 4 to 8 always stand free, each in a widget of its own. In the third form, »lose«, the gryphons and the shared widget go: each bar, the game menu, the bag bar and the experience bar stands in a widget of its own, with its own ground and gold corner, moved in the edit mode, at first scattered over the screen so that arranging them is plainly the next step; each free bar stacks its keys 1, 2, 3, 4, 6 or 12 to a row and each area is drawn small, normal or large - 80, 100 or 125 per cent - as the »Leisten« page says, which Barsettings.lua draws. Blizzard's eight bars and experience bars are put away in a hidden frame and put back there whenever Blizzard's managed layout takes them out again; nothing protected is moved in a fight. The game's range dot, which an unbound key shows in its key's corner, is drawn in the game's Arial Narrow by the action key, since our faces lack the glyph; the bars are laid anew when the game's Edit Mode layouts arrive, late on a character's first login. Every key is LibVGA's action key, its meta-object (K0883, K0860): VGA.ActionKey.create makes it whole - the template's parts laid away, the icon cropped, the cell dress, the shimmer, the hotkey's face, the auto attack's quiet flash and checked fill and its running frame (K0881) -, VGA.ActionKey.update lays it; the bars only fill it. The game's experience and reputation bars go away with their manager, StatusTrackingBarManager, never one by one: each bar asks its parent to check the layout, and under any other parent Edit Mode faults (K0972). Each layout of the bars' widget ends by laying the bars above it anew - the stance bar, the work bar and the emote bar -, so a change of form never leaves them at the widget's old height, as »eine Reihe« did, far above the row (K1072). The free form's first places, as the owner ordered them (K1075), each hung from the screen's edges or from another area, so they hold at every resolution: the experience bar at the foot in the middle, bar one eight above it, bars two and three stacked on it as close as the keys stand in a bar, three draft pixels from key to key - the areas, each eight wider than its bar all round, overlap for it, and their ground is 0 unless the player sets one (K1174; eight apart until then); bars four and five at the right edge, six and seven at the left, upright four and five, eight in the middle of the screen; the main menu at the far left and the bags at the far right, at the experience bar's foot (K1173; before at bar one's); the stance, work and emote bars hang from bars one and three (addon.read_loose_area). A place moved by the player wins; these are where »Zurücksetzen« returns. The minibars' row above the widget: in the forms of one and two rows the four minibars stand side by side above the bars' widget, stance, pet, emotes, work, the outer two at its edges - without a stance or totem bar the pet bar stands at the left edge where the stance bar starts (K1335) -, the totem bar right of the stance bar, eight draft pixels from it, at the left edge without one, the two one item of the row (K1258) and the pet and emote bars between them so that every gap is the same at every scale, at least eight draft pixels, else the pet bar stands centred one row above the other three (addon.read_minibar_place, K1078); without a pet the emote bar stands centred above the widget, as before the row (K1082). A slot given a learnt spell's newest rank by vga.ui/Newrank.lua is marked by addon.update_new_rank: kept fresh as a pushed spell's, so its key shimmers until the spell is cast, and every key on it flares through the key's own VGA.ActionKey.update_flare (K1268).

-- {K1335} {K1268} {K1258} {K1198} {K1175} {K1174} {K1173} {K1159} {K1154} {K1146} {K1142} {K1082} {K1078} {K1075} {K1072} {K0972} {K0793} {K0375} {K0376} {K0377} {K0380} {K0382} {K0384} {K0385} {K0419} {K0482} {K0503} {K0506} {K0561} {K0562} {K0568} {K0573} {K0883} {K0881} {K0860}

local _, addon = ...
local VGA = LibVGA
for _, key in ipairs({ "bar1", "bar2", "bar3" }) do VGA.Settings.create({ key = key, default = 0, ground = true }) end
VGA.Settings.create({ key = "mainbar_form", default = "two", lays = "all" })
VGA.Settings.create({ key = "mainbar_count", default = "three", lays = "all" })
VGA.Settings.create({ key = "bar_end_left", default = "gryphon", lays = "all" })
VGA.Settings.create({ key = "bar_end_right", default = "gryphon", lays = "all" })
local KEYS = 12
local BACK_LAYERS = 3
local BACKING = { 0.05, 0.05, 0.06 }
local END_FIGURES = { dragon = "EndDragon", wolf = "EndWolf", bear = "EndBear", lion = "EndLion", raptor = "EndRaptor", knight = "EndKnight" }
local END_SHARE = 207 / 256
local END_OUTWARD = { knight = 16 }
local BARS = {
    { name = "VGAActionBar", page = 1, command = "ACTIONBUTTON" },
    { name = "VGASecondBar", page = 6, command = "MULTIACTIONBAR1BUTTON", blizzard = "MultiBarBottomLeft" },
    { name = "VGAThirdBar", page = 5, command = "MULTIACTIONBAR2BUTTON", blizzard = "MultiBarBottomRight" },
    { name = "VGAFourthBar", page = 3, command = "MULTIACTIONBAR3BUTTON", blizzard = "MultiBarRight", visible = "MultiBar3_IsVisible" },
    { name = "VGAFifthBar", page = 4, command = "MULTIACTIONBAR4BUTTON", blizzard = "MultiBarLeft", visible = "MultiBar4_IsVisible" },
    { name = "VGASixthBar", page = 13, command = "MULTIACTIONBAR5BUTTON", blizzard = "MultiBar5", visible = "MultiBar5_IsVisible" },
    { name = "VGASeventhBar", page = 14, command = "MULTIACTIONBAR6BUTTON", blizzard = "MultiBar6", visible = "MultiBar6_IsVisible" },
    { name = "VGAEighthBar", page = 15, command = "MULTIACTIONBAR7BUTTON", blizzard = "MultiBar7", visible = "MultiBar7_IsVisible" },
}
local ALWAYS_FREE = 4
local PAGES = "[vehicleui][possessbar] 12; [overridebar] 14; [shapeshift] 13; [bar:2] 2; [bar:3] 3; [bar:4] 4; [bar:5] 5; [bar:6] 6; [bonusbar:5] 11; [bonusbar:4] 10; [bonusbar:3] 9; [bonusbar:2] 8; [bonusbar:1] 7; 1"
local TURN_PAGE = [[
    for index = 1, 12 do
        self:GetFrameRef("key" .. index):SetAttribute("actionpage", newstate)
    end
]]
local COLUMNS = { 12, 6, 4, 3, 2, 1 }
local LOOSE_AREAS = { "xpbar", "menu", "bags" }
local EDGE = 14
local STACK = 8
local CLOSE = { "bar2", "bar3" }
local LOOSE_PLACES = {
    { "xpbar", "BOTTOM", "screen", "BOTTOM", 0, EDGE }, { "bar1", "BOTTOM", "xpbar", "TOP", 0, STACK },
    { "bar2", "BOTTOM", "bar1", "TOP", 0, STACK }, { "bar3", "BOTTOM", "bar2", "TOP", 0, STACK },
    { "bar4", "RIGHT", "screen", "RIGHT", -EDGE, 0 }, { "bar5", "RIGHT", "bar4", "LEFT", -STACK, 0 },
    { "bar6", "LEFT", "screen", "LEFT", EDGE, 0 }, { "bar7", "LEFT", "bar6", "RIGHT", STACK, 0 },
    { "bar8", "CENTER", "screen", "CENTER", 0, 0 },
    { "menu", "BOTTOMLEFT", "screen", "BOTTOMLEFT", EDGE, 0 }, { "bags", "BOTTOMRIGHT", "screen", "BOTTOMRIGHT", -EDGE, 0 },
}
local UPRIGHT = { [4] = 1, [5] = 1 }
local ABOVE = { "stancebar", "workbar", "petbar", "emotebar" }
local MINIBARS = { "VGAStancebar", "VGAPetbar", "VGAEmotebar", "VGAWorkbar" }
local ROW_LEAST = 8
local ROW_INWARD = 16
local ROW_ABOVE = 4
local mainbar
local kept = {}

local read_draft = VGA.Scale.read_draft_size

local function read_one_row()
    return VGA.Settings.read("mainbar_form") == "one"
end

local function read_loose()
    return VGA.Settings.read("mainbar_form") == "loose"
end

local function read_three()
    return not read_one_row() or VGA.Settings.read("mainbar_count") ~= "two"
end

local function check_free(index)
    return index >= ALWAYS_FREE or read_loose()
end

local function read_columns(index)
    if not check_free(index) then return KEYS end
    local wanted = VGA.Settings.read_store("loose_columns")[index]
    for _, count in ipairs(COLUMNS) do
        if count == wanted then return count end
    end
    return UPRIGHT[index] or KEYS
end

local function read_shown(index)
    if not read_loose() and index <= 2 then return true end
    if not read_loose() and index == 3 then return read_three() end
    local shown = VGA.Settings.read_store("bars_shown")[index]
    if shown == nil then return index < ALWAYS_FREE end
    return shown
end

local function write_blizzard_shown()
    for index = ALWAYS_FREE, #BARS do
        local visible = _G[BARS[index].visible]
        if VGA.Settings.read_store("bars_shown")[index] == nil then
            VGA.Settings.write_store("bars_shown", index, visible and visible() and true or false)
        end
    end
end

local function create_bar(name, page, command)
    local bar = CreateFrame("Frame", name, UIParent, "SecureHandlerStateTemplate")
    bar.page = page
    bar.keys = {}
    for index = 1, KEYS do
        bar.keys[index] = VGA.ActionKey.create(bar, { name = name .. "Key", index = index, command = command })
        bar:SetFrameRef("key" .. index, bar.keys[index])
    end
    return bar
end

local function update_bar_layout(bar, columns)
    local size, gap = read_draft(38), read_draft(3)
    local rows = KEYS / columns
    bar:SetSize(columns * size + (columns - 1) * gap, rows * size + (rows - 1) * gap)
    for index, key in ipairs(bar.keys) do
        local column, row = (index - 1) % columns, math.floor((index - 1) / columns)
        VGA.ActionKey.update(key, { size = size, across = column * (size + gap), down = row * (size + gap) })
    end
end

local function update_bindings()
    for index, bar in ipairs(mainbar.bars) do
        ClearOverrideBindings(bar)
        for _, key in ipairs(read_shown(index) and bar.keys or {}) do
            for _, binding in ipairs({ GetBindingKey(key.command) }) do
                SetOverrideBindingClick(bar, false, binding, key:GetName(), "LeftButton")
            end
        end
    end
end

local function update_kept_away(blizzard)
    if blizzard:GetParent() ~= mainbar.hider and not InCombatLockdown() then blizzard:SetParent(mainbar.hider) end
end

local function update_put_away()
    if not mainbar.hider then
        mainbar.hider = CreateFrame("Frame")
        mainbar.hider:Hide()
    end
    local blizzards = { MainActionBar, StatusTrackingBarManager }
    for _, bar in ipairs(BARS) do blizzards[#blizzards + 1] = bar.blizzard and _G[bar.blizzard] end
    for _, blizzard in pairs(blizzards) do
        if blizzard and not kept[blizzard] then
            kept[blizzard] = true
            hooksecurefunc(blizzard, "SetParent", function(frame) VGA.Safely.update("mainbar kept", update_kept_away, frame) end)
        end
        if blizzard then update_kept_away(blizzard) end
    end
end

local function read_width(frame)
    if not frame then return 0 end
    return frame:GetWidth() * frame:GetEffectiveScale() / mainbar.first_bar:GetEffectiveScale()
end

local function read_row_shift(two, gap)
    local bar = mainbar.first_bar:GetWidth()
    local micro, bags = read_width(addon.game_menu), read_width(addon.bag_row)
    local count = two and 1 or (read_three() and 3 or 2)
    local bars = count * bar + (count - 1) * gap
    local total = micro + gap + bars + addon.read_page_switch_reach() + gap + bags
    return -total / 2 + micro + gap + bar / 2
end

local function update_rows()
    local first, second, third = mainbar.first_bar, mainbar.second_bar, mainbar.third_bar
    local two, gap = not read_one_row(), read_draft(14)
    addon.update_page_switch(first)
    local shift = read_row_shift(two, gap)
    first:ClearAllPoints()
    first:SetPoint("BOTTOM", UIParent, "BOTTOM", shift, gap)
    second:ClearAllPoints()
    third:ClearAllPoints()
    local above = (addon.read_experience_height() + 2 * read_draft(5)) / first:GetScale()
    third:SetShown(read_three())
    if two and read_three() then
        second:SetPoint("BOTTOMRIGHT", first, "TOP", -gap / 2 - shift, above)
        third:SetPoint("LEFT", second, "RIGHT", gap, 0)
    elseif two then
        second:SetPoint("BOTTOM", first, "TOP", -shift, above)
    else
        second:SetPoint("LEFT", first, "RIGHT", gap + addon.read_page_switch_reach(), 0)
        third:SetPoint("LEFT", second, "RIGHT", gap, 0)
    end
    return two
end

local function update_sides()
    local first = mainbar.first_bar
    local last = read_one_row() and (read_three() and mainbar.third_bar or mainbar.second_bar) or first
    if addon.game_menu then
        addon.game_menu:ClearAllPoints()
        addon.game_menu:SetPoint("RIGHT", first, "LEFT", -read_draft(14), 0)
    end
    if addon.bag_row then
        addon.bag_row:ClearAllPoints()
        addon.bag_row:SetPoint("LEFT", last == first and addon.page_switch or last, "RIGHT", read_draft(14), 0)
    end
    return last
end

local function read_outer(one, other, side)
    if not one then return other end
    local reach = side == "LEFT" and "GetLeft" or "GetRight"
    local mine = (one[reach](one) or 0) * one:GetEffectiveScale()
    local theirs = (other[reach](other) or 0) * other:GetEffectiveScale()
    if side == "LEFT" then return mine <= theirs and one or other end
    return mine >= theirs and one or other
end

local function update_widget(two, last)
    local pad = read_draft(8)
    local first = mainbar.first_bar
    local left = read_outer(addon.game_menu, two and mainbar.second_bar or first, "LEFT")
    local right = read_outer(addon.bag_row, two and (read_three() and mainbar.third_bar or mainbar.second_bar) or last, "RIGHT")
    mainbar:ClearAllPoints()
    mainbar:SetPoint("LEFT", left, "LEFT", -pad, 0)
    mainbar:SetPoint("RIGHT", right, "RIGHT", pad, 0)
    mainbar:SetPoint("BOTTOM", first, "BOTTOM", 0, -pad)
    mainbar:SetPoint("TOP", two and mainbar.second_bar or first, "TOP", 0, pad + (two and 0 or addon.read_experience_height() + read_draft(5)))
    VGA.Frame.update(mainbar)
end

local function update_experience()
    local block, pad = mainbar.experience, read_draft(8)
    block:ClearAllPoints()
    block:SetPoint("LEFT", mainbar, "LEFT", pad, 0)
    block:SetPoint("RIGHT", mainbar, "RIGHT", -pad, 0)
    block:SetPoint("BOTTOM", mainbar.first_bar, "TOP", 0, read_draft(5))
    block:SetHeight(addon.read_experience_height())
    addon.update_experience(block)
end

local function update_backs(holder, file, atlas, top, right)
    for _, back in ipairs(holder.backs) do
        if atlas then back:SetAtlas(atlas) else back:SetTexture(file) end
        back:SetTexCoord(0, right or 1, top or 0, 1)
        back:SetVertexColor(BACKING[1], BACKING[2], BACKING[3], 1)
    end
end

local function read_end_overlap(side)
    return read_draft(34 - (END_OUTWARD[VGA.Settings.read("bar_end_" .. side)] or 0))
end

local function update_end_art(holder, side)
    local file = END_FIGURES[VGA.Settings.read("bar_end_" .. side)]
    holder.foot = 0
    if file then
        local name = VGA.MEDIA .. file .. (side == "left" and "Left" or "Right")
        holder.art:SetTexture(name)
        holder.art:SetTexCoord(0, END_SHARE, 0, 1)
        update_backs(holder, name, nil, 0, END_SHARE)
    else
        holder.art:SetAtlas("ui-hud-actionbar-gryphon-" .. side)
        holder.art:SetTexCoord(0, 1, 0, 1)
        update_backs(holder, nil, "ui-hud-actionbar-gryphon-" .. side)
    end
    return read_end_overlap(side), math.floor(read_draft(95) * 154 / 95 + 0.5), read_draft(95)
end

local function update_gryphons()
    for side, gryphon in pairs(mainbar.gryphons) do
        local overlap, width, height = update_end_art(gryphon, side)
        gryphon:SetSize(width, height)
        gryphon:ClearAllPoints()
        if side == "left" then
            gryphon:SetPoint("BOTTOMRIGHT", mainbar, "BOTTOMLEFT", overlap, -gryphon.foot)
        else
            gryphon:SetPoint("BOTTOMLEFT", mainbar, "BOTTOMRIGHT", -overlap, -gryphon.foot)
        end
    end
end

local function read_natural_width(two)
    local gap, bar = read_draft(14), mainbar.first_bar:GetWidth()
    local micro = addon.game_menu and addon.game_menu:GetWidth() * mainbar.base.micro or 0
    local bags = addon.bag_row and addon.bag_row:GetWidth() * mainbar.base.bags or 0
    local count = two and 1 or (read_three() and 3 or 2)
    local bottom = micro + gap + count * bar + addon.read_page_switch_reach() + (count - 1) * gap + gap + bags
    local top = two and (read_three() and 2 * bar + gap or bar) or 0
    local gryphon = 2 * math.floor(read_draft(95) * 154 / 95 + 0.5) - read_end_overlap("left") - read_end_overlap("right")
    return math.max(bottom, top) + 2 * read_draft(8) + gryphon
end

local function read_whole_fit(fit)
    if not (GetPhysicalScreenSize and PixelUtil and PixelUtil.GetPixelToUIUnitFactor) then return fit end
    local key = read_draft(38)
    local pixels = key * fit * UIParent:GetEffectiveScale() / PixelUtil.GetPixelToUIUnitFactor()
    if pixels < 1 then return fit end
    return fit * math.floor(pixels) / pixels
end

local function update_fit()
    local fit = read_whole_fit(math.min(1, UIParent:GetWidth() / read_natural_width(not read_one_row())))
    for _, frame in ipairs({ mainbar.first_bar, mainbar.second_bar, mainbar.third_bar, mainbar.gryphons.left, mainbar.gryphons.right }) do
        frame:SetScale(fit)
    end
    if addon.game_menu then addon.game_menu:SetScale(mainbar.base.micro * fit) end
    if addon.bag_row then addon.bag_row:SetScale(mainbar.base.bags * fit) end
end

local function update_area(key, inner, width, height)
    VGA.KeyBar.update(mainbar.areas[key], { inner = inner, inner_width = width, inner_height = height })
end

local function update_loose_blizzard(key, frame, base)
    if not frame then return end
    frame:SetParent(mainbar.areas[key])
    frame:SetScale(base * VGA.Scale.read_size_step(key))
    update_area(key, frame, frame:GetWidth(), frame:GetHeight())
end

local function update_free_bars()
    for index, bar in ipairs(mainbar.bars) do
        local area = mainbar.areas["bar" .. index]
        area:SetShown(check_free(index) and read_shown(index))
        if check_free(index) then
            update_bar_layout(bar, read_columns(index))
            bar:SetParent(area)
            bar:SetScale(VGA.Scale.read_size_step("bar" .. index))
            bar:SetShown(read_shown(index))
            update_area("bar" .. index, bar, bar:GetWidth(), bar:GetHeight())
        end
    end
end

local function update_edge_heights()
    local foot = mainbar.areas.xpbar:GetBottom()
    if not foot then return end
    for _, key in ipairs({ "menu", "bags" }) do
        local area = mainbar.areas[key]
        area.place_default[5] = foot
        VGA.Place.update(area)
    end
end

local function update_stack_close()
    local close = read_draft(3) - 2 * VGA.KeyBar.read_padding()
    for _, key in ipairs(CLOSE) do
        local area = mainbar.areas[key]
        area.place_default[5] = close
        VGA.Place.update(area)
    end
end

local function update_loose()
    update_loose_blizzard("menu", addon.game_menu, mainbar.base.micro)
    update_loose_blizzard("bags", addon.bag_row, mainbar.base.bags)
    local block = mainbar.experience
    block:SetParent(mainbar.areas.xpbar)
    block:SetScale(VGA.Scale.read_size_step("xpbar"))
    block:SetSize(KEYS * read_draft(38) + (KEYS - 1) * read_draft(3), addon.read_experience_height())
    update_area("xpbar", block, block:GetWidth(), block:GetHeight())
    addon.update_experience(block)
    update_stack_close()
    update_edge_heights()
end

local function update_form()
    local loose = read_loose()
    mainbar:SetShown(not loose)
    for _, gryphon in pairs(mainbar.gryphons) do gryphon:SetShown(not loose) end
    for _, key in ipairs(LOOSE_AREAS) do mainbar.areas[key]:SetShown(loose) end
    mainbar.base = mainbar.base or {
        micro = 1, bags = 1, micro_parent = UIParent, bags_parent = UIParent,
    }
    if loose then return true end
    if addon.game_menu then addon.game_menu:SetParent(mainbar.base.micro_parent) end
    if addon.bag_row then addon.bag_row:SetParent(mainbar.base.bags_parent) end
    for _, bar in ipairs({ mainbar.first_bar, mainbar.second_bar, mainbar.third_bar }) do bar:SetParent(UIParent) end
    mainbar.experience:SetParent(mainbar)
    mainbar.experience:SetScale(1)
    return false
end

addon.main_pages = PAGES

addon.bars = {
    count = #BARS, columns = COLUMNS, always_free = ALWAYS_FREE,
    read_columns = read_columns, read_shown = read_shown, check_free = check_free, read_loose = read_loose, read_one_row = read_one_row,
}

function addon.update_bar_bindings()
    if mainbar and not InCombatLockdown() then update_bindings() end
end

function addon.read_bars_anchor()
    if mainbar and read_loose() then return mainbar.areas.bar1 end
    return mainbar
end

local function read_minibar_width(name, placed)
    local bar = _G[name]
    if not bar then return 0 end
    if name == "VGAPetbar" then return (UnitExists("pet") or placed == name) and bar:GetWidth() or 0 end
    if not bar:IsShown() then return 0 end
    if name == "VGAWorkbar" then return addon.read_work_width() end
    local width = bar:GetWidth()
    return width > 1 and width or 0
end

local function read_left_width()
    local stance, totem = read_minibar_width("VGAStancebar"), read_minibar_width("VGATotembar")
    if stance > 0 and totem > 0 then return stance + VGA.Scale.read_draft_size(ROW_LEAST) + totem end
    return stance + totem
end

local function read_row_items(placed, lifted)
    local items = {}
    local pet_first = lifted ~= "VGAPetbar" and read_minibar_width("VGAPetbar", placed) > 0
    for index, name in ipairs(MINIBARS) do
        local width = name == "VGAStancebar" and read_left_width() or read_minibar_width(name, placed)
        local edge = (index == 1 and not pet_first) or index == #MINIBARS
        if name ~= lifted and (width > 0 or edge) then items[#items + 1] = { name = name, width = width } end
    end
    return items
end

local function read_row_gap(items, span)
    local taken = 0
    for _, item in ipairs(items) do taken = taken + item.width end
    return (span - taken) / (#items - 1)
end

local function read_row_left(items, name, left, gap)
    for _, item in ipairs(items) do
        if item.name == name then return left end
        left = left + item.width + gap
    end
    return left
end

function addon.read_minibar_place(name)
    local widget = addon.read_bars_anchor()
    local scale = VGAActionBar and VGAActionBar:GetScale() or 1
    local inward = VGA.Scale.read_draft_size(ROW_INWARD)
    local left, right = widget:GetLeft() / scale + inward, widget:GetRight() / scale - inward
    local bottom = (widget:GetTop() + ROW_ABOVE) / scale
    if name == "VGATotembar" then
        local stance = read_minibar_width("VGAStancebar")
        return left + stance + (stance > 0 and VGA.Scale.read_draft_size(ROW_LEAST) or 0), bottom
    end
    if name == "VGAEmotebar" and read_minibar_width("VGAPetbar") == 0 then return (left + right - read_minibar_width(name)) / 2, bottom end
    local items = read_row_items(name)
    local gap = read_row_gap(items, right - left)
    if gap >= VGA.Scale.read_draft_size(ROW_LEAST) or read_minibar_width("VGAPetbar", name) == 0 then return read_row_left(items, name, left, gap), bottom end
    if name == "VGAPetbar" then return (left + right - VGAPetbar:GetWidth()) / 2, bottom + VGAPetbar:GetHeight() + VGA.Scale.read_draft_size(ROW_ABOVE) end
    items = read_row_items(name, "VGAPetbar")
    return read_row_left(items, name, left, read_row_gap(items, right - left)), bottom
end

function addon.update_minibar_middle()
    VGA.Module.update("totembar")
    VGA.Module.update("petbar")
    VGA.Module.update("emotebar")
end

local function update_bars_above()
    for _, key in ipairs(ABOVE) do VGA.Module.update(key) end
end

local function update_mainbar()
    if not mainbar then return end
    if InCombatLockdown() then
        addon.update_experience(mainbar.experience)
        return
    end
    update_put_away()
    addon.update_game_menu()
    local loose = update_form()
    update_free_bars()
    if loose then
        update_loose()
        return update_bars_above()
    end
    update_experience()
    update_bar_layout(mainbar.first_bar, KEYS)
    update_bar_layout(mainbar.second_bar, KEYS)
    update_bar_layout(mainbar.third_bar, KEYS)
    update_fit()
    local two = update_rows()
    local last = update_sides()
    update_widget(two, last)
    update_gryphons()
    update_bars_above()
end

local function create_gryphons()
    local gryphons = {}
    for _, side in ipairs({ "left", "right" }) do
        local holder = CreateFrame("Frame", nil, UIParent)
        holder:SetFrameStrata("MEDIUM")
        holder:SetFrameLevel(100)
        holder.backs = {}
        for layer = 1, BACK_LAYERS do
            local back = holder:CreateTexture(nil, "ARTWORK", nil, layer)
            back:SetAllPoints()
            back:SetVertexColor(BACKING[1], BACKING[2], BACKING[3], 1)
            holder.backs[layer] = back
        end
        holder.art = holder:CreateTexture(nil, "OVERLAY")
        holder.art:SetAllPoints()
        holder.art:SetAtlas("ui-hud-actionbar-gryphon-" .. side)
        gryphons[side] = holder
    end
    return gryphons
end

local function update_mainbar_safely()
    VGA.Safely.update("mainbar", update_mainbar)
end

local relayout_pending = false

local function update_relayout_now()
    relayout_pending = false
    update_mainbar_safely()
end

local function update_relayout_soon()
    if relayout_pending then return end
    relayout_pending = true
    C_Timer.After(0, update_relayout_now)
end

local function write_pushed(spell, slot)
    VGA.Settings.write_store("key_fresh", slot, spell)
end

function addon.update_new_rank(slot, spell)
    write_pushed(spell, slot)
    if not mainbar then return end
    for _, bar in ipairs(mainbar.bars) do
        for _, key in ipairs(bar.keys) do
            if key.action == slot then VGA.ActionKey.update_flare(key) end
        end
    end
end

local function delete_used(spell)
    for slot, fresh in pairs(VGA.Settings.read_store("key_fresh")) do
        if fresh == spell then VGA.Settings.write_store("key_fresh", slot, nil) end
    end
end

local function check_fresh_key(key)
    local slot = key.action
    local spell = slot and VGA.Settings.read_store("key_fresh")[slot]
    if not spell then return false end
    local kind, id = GetActionInfo(slot)
    if kind == "spell" and id == spell then return true end
    VGA.Settings.write_store("key_fresh", slot, nil)
    return false
end

local function update_key_shimmer()
    if not mainbar then return end
    local phase, side = VGA.Shimmer.read_phase(), read_draft(38)
    for _, bar in ipairs(mainbar.bars) do
        for _, key in ipairs(bar.keys) do
            if key:IsVisible() and check_fresh_key(key) then
                VGA.Shimmer.update_phase(key, phase, side)
                key.vga_fresh = true
            elseif key.vga_fresh then
                VGA.Shimmer.delete(key)
                key.vga_fresh = false
            end
        end
    end
end

local function update_key_shimmer_safely()
    VGA.Safely.update("mainbar shimmer", update_key_shimmer)
end

local function create_area(spot, areas)
    return VGA.KeyBar.create({ name = "VGALoose" .. spot[1], key = spot[1], point = spot[2], relative = spot[3] ~= "screen" and areas[spot[3]] or nil, relative_point = spot[4], x = spot[5], y = spot[6] })
end

local function create_areas()
    local areas = {}
    for _, spot in ipairs(LOOSE_PLACES) do areas[spot[1]] = create_area(spot, areas) end
    return areas
end


function addon.read_loose_area(key)
    return mainbar and mainbar.areas[key]
end

local function create_mainbar()
    local widget = VGA.Frame.create({ name = "VGAMainbar", parent = UIParent })
    widget:SetFrameStrata("BACKGROUND")
    widget.place_key = "mainbar"
    widget.corner:SetScript("OnClick", function() VGA.Safely.update("options", VGA.WidgetRows.render, { key = "mainbar" }) end)
    widget.bars = {}
    for index, bar in ipairs(BARS) do widget.bars[index] = create_bar(bar.name, bar.page, bar.command) end
    widget.first_bar, widget.second_bar, widget.third_bar = widget.bars[1], widget.bars[2], widget.bars[3]
    widget.first_bar:SetAttribute("_onstate-page", TURN_PAGE)
    RegisterStateDriver(widget.first_bar, "page", PAGES)
    widget.experience = addon.create_experience(widget)
    widget.gryphons = create_gryphons()
    widget.areas = create_areas()
    mainbar = widget
    write_blizzard_shown()
    if EventRegistry then EventRegistry:RegisterCallback("EditMode.Exit", update_mainbar_safely, mainbar) end
    for _, blizzard in ipairs({ MicroMenu, MicroMenuContainer, BagsBar }) do
        if blizzard and blizzard.Layout then hooksecurefunc(blizzard, "Layout", update_relayout_soon) end
    end
    widget:SetScript("OnUpdate", update_key_shimmer_safely)
    VGA.Module.create({ key = "mainbar", title = VGA.TEXTS.bars, icon = "TabBars", update = update_mainbar, tab = addon.create_bars_page })
    update_bindings()
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_XP_UPDATE", "UPDATE_EXHAUSTION", "UI_SCALE_CHANGED", "UPDATE_BINDINGS", "EDIT_MODE_LAYOUTS_UPDATED", "SPELLS_CHANGED", "PLAYER_LEVEL_UP", "SPELL_PUSHED_TO_ACTIONBAR" }) do
    pcall(events.RegisterEvent, events, name)
end
pcall(events.RegisterUnitEvent, events, "UNIT_SPELLCAST_SUCCEEDED", "player")
events:SetScript("OnEvent", function(_, event, first, second, third)
    if event == "SPELL_PUSHED_TO_ACTIONBAR" then
        if second and second > 0 then write_pushed(first, second) end
        update_relayout_soon()
        return
    end
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        if first == "player" then delete_used(third) end
        return
    end
    if event == "SPELLS_CHANGED" or event == "PLAYER_LEVEL_UP" then
        update_relayout_soon()
        return
    end
    if event == "PLAYER_LOGIN" then VGA.Safely.update("mainbar login", create_mainbar) end
    if event == "UPDATE_BINDINGS" and mainbar and not InCombatLockdown() then VGA.Safely.update("mainbar keys", update_bindings) end
    update_mainbar_safely()
end)
