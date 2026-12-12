-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's one settings dialog as the accepted draft orders it (manual/view/vga-settings.html), LibVGA's window with pages (VGA.Window.create_paged, K0790), standing high on the screen, its top fixed, as tall as its tallest tab, whichever is shown, so no content ever changes the dialog's size (K0637), as wide as its sidebar and its widest page: at the left a sidebar in the way of the macOS System Settings (Sidebar.lua, K0565) - Darstellung: Allgemein; Im Kampf: Einheiten, Plaketten, Bögen, Schadensmesser (K0721); Leisten: Aktionsleisten, Erfahrung; Welt: Quests, Minimap, Taschen, Auktionen; Hilfen: Komfort, Hinweise (K1272); set apart Anordnen and Profile -, at the right the chosen page under its title, as many rows a page as its room holds - the seven of the UX adviser's draft (K0383) a guide, never a limit -, and where a page grows unclear, a new tab or a row moved to the tab it belongs to (K0990); Allgemein ending in the red »Alles zurücksetzen …«, which asks once; the last tab, Anordnen, reached from everywhere, with the alignment - free or on a grid of eight or of sixteen pixels - and the gold »Anordnen …«, which closes the dialog and shows the handles; every choice working at once - a new face measured again a moment later, when the game has loaded its file, so that every width follows it; the one menu there is - a widget's gold corner opens it on the widget's tab, the widget's own settings in the group »Widgets« at the tab's foot; and the command /vga. The units' page switches the game's own »Ziel des Ziels« (showTargetOfTarget, K0696), out of combat. It chooses too the mark a unit with PvP on wears, »PvP-Zeichen: Dolch | Schwerter«, the dagger by default (pvp_mark, K1367). The page Komfort, with the star, gathers the game's own conveniences, out of combat: »Schnell plündern« (autoLootDefault, K0705) and »Zauber auf Fenster unter der Maus« (enableMouseoverCast, K0697), moved there from the bags' and the units' pages (K0712). The page Komfort carries the reading time after an answer in the talk with a figure - a slider from »sofort« to three seconds in half seconds, one by default (VGA.Settings.KEYS.talk_delay, K0841, K0889). It carries too the immersion in the talk, on by default: the figure sends its bubbles one by one at twenty-five letters a second with typing dots (K0844, K0889). It carries »Quests ohne Dialog«, off by default (the setting quest_auto, vga.ui/Questauto.lua, K0981), and »Karte des Spiels« (K0990). Beneath Komfort the tab »Hinweise«, with a bell, a switch for each kind of LibVGA's toast - quests, places (K1044), discoveries, the character's rise, the rest area, the map's features, the mail, PvP, duels, trade, gear, bags, other notices (K1040) -, each with its explanation in its tooltip - beneath its label until K1275, which kept the grouped page and so the dialog on the screen - and a stripe in its kind's rim colour before it, all on by default, and at the end »Anzeigedauer«, two, four or six seconds, four by default (K1041), and »Hintergrund«, the toasts' ground at 25, 50, 75 or 100 per cent, 75 by default (K1062) (VGA.Toast.read_notice_on, VGA.Toast.write_notice, manual/view/vga-toast-colours.html, K1035); the comfort page's one switch of K1031 is gone. And where the bags' fixed items stand, »Rechts unten« at the end by default or »Links oben« at the start (the setting bag_pins_place, K0898). Every row of its pages and of every tab of vga.ui is LibVGA's row, made by its one maker with the control's object and plan (VGA.Row.create, K1129; before, a maker a control, K0872), a choice between »An« and »Aus« LibVGA's switch; the pages' rows are laid by VGA.RowList. The tab »Hinweise« switches the toast of rare creatures from SilverDragon too (»Seltene Wesen«, K1080). The switch of quests without dialogue carries a tip: Shift held while speaking opens the talk as before (K1092). Beneath »Welt« after »Taschen« stands vga.auctions' page »Auktionen« (module auctionhouse, K1221). In the tester's mode, while an addon has written a guide, »Allgemein« ends with the row »Testanleitung« and its button »Öffnen …«, which opens LibVGA's guide (VGA.Guide, K1242). A switch that stands on two pages for one setting - »Neuen Rang einsetzen« on Komfort and on Leisten (K1269), »Quests ohne Dialog« on Komfort and on Quests (K1272) - is LibVGA's row made from VGA.SettingsWindow.read_shared_row(key), kept on its page under that key, and writes through VGA.SettingsWindow.write_shared_switch(key, on), which writes the setting and lays every page's row kept under that key alike, so both always show the same state. Since K1272 Komfort is the overview of every automatic helper, in three headed groups - »Von selbst«: Schnell plündern, Quests ohne Dialog, Neuen Rang einsetzen, Für Buffs bedanken (K1362); »Bedienung«: Zauber auf Fenster unter der Maus, Tooltip festhalten nach, Karte des Spiels; »Gespräch«: Lesezeit nach Antwort, Immersion im Gespräch -, »Feste Gegenstände in den Taschen« moved to Taschen; »Hinweise« holds its fourteen switches in five headed groups by the colour of their toast - Quests und Entdeckungen, Orte und Post, Kampf, Habe und Begegnungen, Sonstiges - and a sixth, »Darstellung«, with »Anzeigedauer« and »Hintergrund«, the toasts' ground a slider as every »Hintergrund« is; the tab »Kompatibilität« is gone into »Auktionen«. A row greyed exists and is fixed now, showing its value; a row hidden does not exist in this state.

-- {K1369} {K1367} {K1362} {K1275} {K1272} {K1269} {K1242} {K1221} {K1217} {K1215} {K1214} {K1160} {K1154} {K1151} {K1146} {K1138} {K1136} {K1134} {K1132} {K1129} {K1092} {K1080} {K1062} {K1044} {K1041} {K1040} {K1035} {K1031} {K0990} {K0981} {K0898} {K0889} {K0872} {K0844} {K0841} {K0811} {K0796} {K0790} {K0268} {K0311} {K0316} {K0324} {K0330} {K0337} {K0383} {K0384} {K0430} {K0565} {K0637} {K0696} {K0697} {K0705} {K0712} {K0721}

local VGA = LibVGA
VGA.SettingsWindow = {}
VGA.SettingsWindow.PLAN = {
    { "key", "string" },
}

local TIP_MOST = 5
local settings
local ORDER = { "mainbar", "experience", "arcs", "meter", "quests", "bags", "auctionhouse", "map" }
local GROUPS = {
    { title = "appearance", keys = { "general" } },
    { title = "in_fight", keys = { "units", "plates", "arcs", "meter" } },
    { title = "bars", keys = { "mainbar", "experience" }, names = { mainbar = "action_bars" } },
    { title = "world", keys = { "quests", "map", "bags", "auctionhouse" } },
    { title = "helps", keys = { "comfort", "notices" } },
    { keys = { "arrange", "profiles" } },
}
local NOTICES = {
    { title = "notices_quests", kinds = { "quest", "discovery", "rise" } },
    { title = "notices_places", kinds = { "place", "rest", "map", "mail" } },
    { title = "notices_fight", kinds = { "pvp", "duel" } },
    { title = "notices_goods", kinds = { "gear", "bags", "trade", "rare" } },
    { title = "notices_other", kinds = { "other" } },
}
local FROM_TOP = 0.12
local FONT_LOADED = 0.3

local function update_top(dialog)
    dialog:StopMovingOrSizing()
    local left, top = dialog:GetLeft(), dialog:GetTop()
    dialog:ClearAllPoints()
    dialog:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
end

local function update_arranging()
    settings:Hide()
    VGA.Place.update_edit({ on = true, own = true })
end

local function update_reset_all()
    VGA.Settings.update_reset()
    VGA.SettingsWindow.render_anew()
end

local function render_guide()
    VGA.Guide.render()
end

local function create_general_page(page)
    local texts = VGA.TEXTS
    local sizes = { "small", "medium", "large" }
    local function write_interface_size(_, index)
        VGA.Settings.write("size", sizes[index])
    end
    local size = VGA.Row.create(page, { label = texts.interface_size, control = VGA.Choice, plan = { labels = { texts.small, texts.medium, texts.large }, chosen = ({ small = 1, medium = 2, large = 3 })[VGA.Settings.read("size")] or 2, on_choose = write_interface_size } })
    local samples, chosen = {}, 1
    for index, key in ipairs(VGA.Settings.KEYS.face.stops) do
        local name, plain = VGA.Face.read_face(key)
        samples[index] = { label = name, sample = "Ag", face = plain }
        if key == VGA.Settings.read("face") then chosen = index end
    end
    local function write_face(_, index)
        VGA.Settings.write("face", VGA.Settings.KEYS.face.stops[index])
        C_Timer.After(FONT_LOADED, VGA.Module.update_all)
    end
    local faces_row = VGA.Row.create(page, { label = "", kind = "wide", control = VGA.PictureChoice, plan = { items = samples, chosen = chosen, on_choose = write_face, kind = "tile" } })
    local function write_background(_, value)
        VGA.Settings.write("ground", value)
    end
    local frames = VGA.Row.create(page, { label = texts.background, control = VGA.Slider, plan = { stops = VGA.Settings.KEYS.ground.stops, value = VGA.Settings.read_ground(), on_change = write_background, on_settle = VGA.Module.update_all } })
    local function write_dialogs(_, value)
        VGA.Settings.write("dialog", value)
    end
    local dialogs = VGA.Row.create(page, { label = texts.dialogs, control = VGA.Slider, plan = { stops = VGA.Settings.KEYS.dialog.stops, value = VGA.Settings.read_dialog_ground(), on_change = write_dialogs } })
    local function write_portraits(_, index)
        VGA.Settings.write("faces", index == 1 and "moving" or "still")
    end
    local faces = VGA.Row.create(page, { label = texts.portraits, control = VGA.Choice, plan = { labels = { texts.animated, texts.still_picture }, chosen = VGA.Settings.read_faces_moving() and 1 or 2, on_choose = write_portraits } })
    local function write_cursor(_, on)
        VGA.Settings.write("cursor", on and "on" or "off")
    end
    local cursor = VGA.Row.create(page, { label = texts.cursor, control = VGA.Switch, plan = { on = VGA.Settings.read_cursor_trail(), on_change = write_cursor } })
    local reset = VGA.Button.create(page, { ask = texts.reset_sure, words = texts.reset_all, kind = "alarm", on_click = update_reset_all })
    local font = VGA.Row.create(page, { label = texts.font, kind = "heading", members = { faces_row } })
    page.rows = { font, faces_row, size, frames, dialogs, faces, cursor }
    if VGA.Maintainer.check_on() and VGA.Guide.check_any() then
        page.rows[#page.rows + 1] = VGA.Row.create(page, { label = texts.guide_row, control = VGA.Button, plan = { words = texts.guide_open, on_click = render_guide } })
    end
    page.foot = { reset }
end

local function write_target_of_target(_, on)
    if InCombatLockdown() then return end
    SetCVar("showTargetOfTarget", on and "1" or "0")
    VGA.Module.update_all()
end

local AURA_PLACES = { "frame", "top", "both" }

local function create_auras_row(page, word, key)
    local texts, chosen = VGA.TEXTS, 1
    for index, place in ipairs(AURA_PLACES) do
        if place == VGA.Settings.read(key) then chosen = index end
    end
    local function write_aura_place(_, index)
        VGA.Settings.write(key, AURA_PLACES[index])
    end
    return VGA.Row.create(page, { label = word, control = VGA.Choice, plan = { labels = { texts.at_frame, texts.top, texts.both }, chosen = chosen, on_choose = write_aura_place } })
end

local function write_mouseover_cast(_, on)
    if InCombatLockdown() then return end
    SetCVar("enableMouseoverCast", on and "1" or "0")
end

local PVP_MARKS = { "dagger", "swords" }

local function create_pvp_mark_row(page)
    local texts = VGA.TEXTS
    local chosen = VGA.Settings.read("pvp_mark") == "swords" and 2 or 1
    local function write_pvp_mark(_, index)
        VGA.Settings.write("pvp_mark", PVP_MARKS[index])
    end
    return VGA.Row.create(page, { label = texts.pvp_mark, control = VGA.Choice, plan = { labels = { texts.pvp_dagger, texts.pvp_swords }, chosen = chosen, on_choose = write_pvp_mark } })
end

local function create_units_page(page)
    local texts = VGA.TEXTS
    local function write_values(_, index)
        VGA.Settings.write("values", index == 2 and "percent" or "absolute")
    end
    page.rows = {
        VGA.Row.create(page, { label = texts.values, control = VGA.Choice, plan = { labels = { texts.absolute, texts.percent }, chosen = VGA.Settings.read_values_percent() and 2 or 1, on_choose = write_values } }),
        VGA.Row.create(page, { label = texts.target_of_target, control = VGA.Switch, plan = { on = GetCVarBool("showTargetOfTarget") or false, on_change = write_target_of_target } }),
        create_auras_row(page, texts.buffs_player, "buffs_player"),
        create_auras_row(page, texts.buffs_target, "buffs_target"),
        create_pvp_mark_row(page),
    }
    for _, row in ipairs(VGA.WidgetRows.create(page, { page_key = "units", entries = {
        { key = "units", title = texts.unit_frames },
        { key = "party", title = texts.party },
    } })) do page.rows[#page.rows + 1] = row end
end

local function create_plates_page(page)
    local texts = VGA.TEXTS
    local function write_level(_, index)
        VGA.Settings.write("plate_level", index == 2 and "number" or "shield")
    end
    local function write_colours(_, index)
        VGA.Settings.write("plate_colours", index == 2 and "original" or "vga")
    end
    local function write_friends(_, index)
        VGA.Settings.write("friend_style", index == 2 and "frame" or "line")
    end
    local function write_guild(_, index)
        VGA.Settings.write("friend_name", index == 1 and "below" or "above")
    end
    page.rows = {
        VGA.Row.create(page, { label = texts.level, control = VGA.Choice, plan = { labels = { texts.shield, texts.number }, chosen = VGA.Settings.read_plate_number() and 2 or 1, on_choose = write_level } }),
        VGA.Row.create(page, { label = texts.level_colours, control = VGA.Choice, plan = { labels = { texts.level_vga, texts.level_original }, chosen = VGA.Settings.read("plate_colours") == "original" and 2 or 1, on_choose = write_colours } }),
        VGA.Row.create(page, { label = texts.friends, control = VGA.Choice, plan = { labels = { texts.line, texts.frame }, chosen = VGA.Settings.read("friend_style") == "frame" and 2 or 1, on_choose = write_friends } }),
        VGA.Row.create(page, { label = texts.guild, control = VGA.Choice, plan = { labels = { texts.above_name, texts.below_name }, chosen = VGA.Settings.read("friend_name") == "above" and 2 or 1, on_choose = write_guild } }),
    }
end

local function write_auto_loot(_, on)
    if InCombatLockdown() then return end
    SetCVar("autoLootDefault", on and "1" or "0")
end

local function read_seconds_labels()
    local labels = { VGA.TEXTS.off }
    for seconds = 1, TIP_MOST do labels[seconds + 1] = string.format(VGA.TEXTS.seconds_short, seconds) end
    return labels
end

local function write_tip_fix_after(_, index)
    VGA.Settings.write("tip_fix_after", index - 1)
end

local function write_talk_delay(_, value)
    VGA.Settings.write("talk_delay", value)
end

local function read_talk_delay_words(value)
    if value <= 0 then return VGA.TEXTS.at_once end
    return (string.format("%g", value):gsub("%.", VGA.TEXTS.decimal_mark)) .. " s"
end

local function create_talk_delay_row(page)
    local row = VGA.Row.create(page, { label = VGA.TEXTS.talk_delay, control = VGA.Slider, plan = { stops = VGA.Settings.KEYS.talk_delay.stops, value = VGA.Settings.read("talk_delay"), on_change = write_talk_delay, render = read_talk_delay_words } })
    return row
end

local function write_talk_immersion(_, on)
    VGA.Settings.write("talk_immersion", on)
end

local function write_game_map(_, on)
    VGA.Settings.write("game_map", on or nil)
end

function VGA.SettingsWindow.write_shared_switch(key, on)
    VGA.Settings.write(key, on)
    for _, page in pairs(settings and settings.pages or {}) do
        if page[key] then VGA.Switch.update(page[key].control, { on = on }) end
    end
end

function VGA.SettingsWindow.read_shared_row(key)
    local texts = VGA.TEXTS
    local function write_shared(_, on) VGA.SettingsWindow.write_shared_switch(key, on) end
    return { label = texts[key], tip = texts[key .. "_tip"], control = VGA.Switch, plan = { on = VGA.Settings.read(key), on_change = write_shared } }
end

local function create_group(page, word, members)
    page.rows[#page.rows + 1] = VGA.Row.create(page, { label = word, kind = "heading", members = members })
    for _, member in ipairs(members) do page.rows[#page.rows + 1] = member end
end

local function create_comfort_page(page)
    local texts = VGA.TEXTS
    page.quest_auto = VGA.Row.create(page, VGA.SettingsWindow.read_shared_row("quest_auto"))
    page.new_rank = VGA.Row.create(page, VGA.SettingsWindow.read_shared_row("new_rank"))
    page.auto_thank = VGA.Row.create(page, VGA.SettingsWindow.read_shared_row("auto_thank"))
    page.rows = {}
    create_group(page, texts.comfort_by_itself, {
        VGA.Row.create(page, { label = texts.auto_loot, control = VGA.Switch, plan = { on = GetCVarBool("autoLootDefault") or false, on_change = write_auto_loot } }),
        page.quest_auto,
        page.new_rank,
        page.auto_thank,
    })
    create_group(page, texts.comfort_handling, {
        VGA.Row.create(page, { label = texts.mouseover_cast, control = VGA.Switch, plan = { on = GetCVarBool("enableMouseoverCast") or false, on_change = write_mouseover_cast } }),
        VGA.Row.create(page, { label = texts.tip_fix_after, control = VGA.Choice, plan = { labels = read_seconds_labels(), chosen = VGA.Settings.read("tip_fix_after") + 1, on_choose = write_tip_fix_after } }),
        VGA.Row.create(page, { label = texts.game_map, control = VGA.Switch, plan = { on = VGA.Settings.read("game_map"), on_change = write_game_map } }),
    })
    create_group(page, texts.comfort_talk, {
        create_talk_delay_row(page),
        VGA.Row.create(page, { label = texts.talk_immersion, control = VGA.Switch, plan = { on = VGA.Settings.read("talk_immersion"), on_change = write_talk_immersion } }),
    })
end

local function create_notice_row(page, kind)
    local texts = VGA.TEXTS
    local function write_notice(_, on) VGA.Toast.write_notice(kind, on) end
    return VGA.Row.create(page, { label = texts["notice_" .. kind], tip = texts["notice_" .. kind .. "_note"], stripe = VGA.Toast.read_rim(kind), control = VGA.Switch, plan = { on = VGA.Toast.read_notice_on(kind), on_change = write_notice } })
end

local function read_stay_labels()
    local labels = {}
    for index, seconds in ipairs(VGA.Toast.read_stays()) do labels[index] = string.format(VGA.TEXTS.seconds_short, seconds) end
    return labels
end

local function read_stay_index()
    for index, seconds in ipairs(VGA.Toast.read_stays()) do
        if seconds == VGA.Toast.read_stay() then return index end
    end
    return 2
end

local function write_toast_stay(_, index)
    VGA.Toast.write_stay(VGA.Toast.read_stays()[index])
end

local function write_toast_ground(_, share)
    VGA.Toast.write_ground(share)
end

local function create_notices_page(page)
    local texts = VGA.TEXTS
    page.rows = {}
    for _, group in ipairs(NOTICES) do
        local members = {}
        for _, kind in ipairs(group.kinds) do members[#members + 1] = create_notice_row(page, kind) end
        create_group(page, texts[group.title], members)
    end
    create_group(page, texts.appearance, {
        VGA.Row.create(page, { label = texts.toast_stay, control = VGA.Choice, plan = { labels = read_stay_labels(), chosen = read_stay_index(), on_choose = write_toast_stay } }),
        VGA.Row.create(page, { label = texts.background, control = VGA.Slider, plan = { stops = VGA.Toast.read_grounds(), value = VGA.Toast.read_ground(), on_change = write_toast_ground } }),
    })
end

local function create_arrange_page(page)
    local texts = VGA.TEXTS
    local function write_alignment(_, index)
        VGA.Settings.write("alignment", ({ "free", "grid", "grid16" })[index])
    end
    page.rows = {
        VGA.Row.create(page, { label = texts.alignment, control = VGA.Choice, plan = { labels = { texts.free, texts.grid, texts.grid16 }, chosen = ({ grid = 2, grid16 = 3 })[VGA.Settings.read("alignment")] or 1, on_choose = write_alignment } }),
    }
    page.foot = { VGA.Button.create(page, { words = texts.arrange, kind = "gold", on_click = update_arranging }) }
end

local function read_pages()
    local texts = VGA.TEXTS
    local pages = {
        { key = "general", title = texts.general, icon = "TabGeneral", build = create_general_page },
        { key = "units", title = texts.units, icon = "TabUnits", build = create_units_page },
        { key = "plates", title = texts.plates, icon = "TabPlates", build = create_plates_page },
        { key = "comfort", title = texts.comfort, icon = "StarFull", build = create_comfort_page },
        { key = "notices", title = texts.notices, icon = "TabNotices", build = create_notices_page },
    }
    for _, key in ipairs(ORDER) do
        local element = VGA.Module.read(key)
        if element and element.tab then
            pages[#pages + 1] = { key = key, title = element.title or key, icon = element.icon, build = element.tab }
        end
    end
    pages[#pages + 1] = { key = "arrange", title = texts.arranging, icon = "TabArrange", build = create_arrange_page }
    pages[#pages + 1] = { key = "profiles", title = texts.profiles, icon = "TabProfiles", build = VGA.ProfilesPage.create }
    return pages
end

local function read_groups(pages)
    local texts, by_key, groups = VGA.TEXTS, {}, {}
    for _, entry in ipairs(pages) do by_key[entry.key] = entry end
    for _, group in ipairs(GROUPS) do
        local made = { title = group.title and texts[group.title], entries = {} }
        for _, key in ipairs(group.keys) do
            local entry = by_key[key]
            if entry then made.entries[#made.entries + 1] = { key = key, icon = entry.icon, title = group.names and texts[group.names[key]] or entry.title } end
        end
        if #made.entries > 0 then groups[#groups + 1] = made end
    end
    return groups
end

local function create_settings()
    local pages = read_pages()
    settings = VGA.PagedWindow.create({ name = "LibVGASettingsDialog", title = "vga.ui · " .. VGA.TEXTS.settings, groups = read_groups(pages), pages = pages })
    settings:HookScript("OnHide", VGA.Eye.update_all_closed)
    settings:SetClipsChildren(true)
    VGA.Window.update(settings, { pin = { dropped = update_top } })
    settings.titles.mainbar = VGA.TEXTS.action_bars
    VGA.Module.create({ key = "settings", update = VGA.SettingsWindow.update })
    VGA.PagedWindow.update(settings, { page = "general" })
end

local function read_foot_height(page)
    return page.foot and VGA.Scale.read_size(2) + 2 * VGA.Scale.read_size(-2) or 0
end

local function update_foot(page)
    local pad = VGA.Scale.read_size(0)
    for index, button in ipairs(page.foot or {}) do
        VGA.Button.update(button)
        button:ClearAllPoints()
        if index == 1 and button.kind ~= "alarm" then
            button:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", pad, VGA.Scale.read_size(-2))
        else
            button:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -pad, VGA.Scale.read_size(-2))
        end
    end
end

function VGA.SettingsWindow.update()
    if not settings then return end
    VGA.Window.update(settings)
    local side, gap = VGA.Sidebar.read_width(settings.sidebar), VGA.Scale.read_size(0)
    local widest = 0
    for _, key in ipairs(settings.order) do
        local page = settings.pages[key]
        page.rows = page.rows or {}
        VGA.RowList.update_shown(page.rows)
        local width, height = VGA.RowList.read_size(page.rows)
        page.wanted = height + read_foot_height(page)
        widest = math.max(widest, width)
    end
    local inner = VGA.Scale.read_size(-4)
    local width = math.max(side + gap + widest, settings.title:GetStringWidth() + VGA.Scale.read_size(6)) + 2 * inner
    VGA.PagedWindow.update(settings, { width = width })
    for _, key in ipairs(settings.order) do
        local page = settings.pages[key]
        VGA.RowList.update(page.rows, { parent = page, top = 0, width = width - 2 * inner - side - gap })
        update_foot(page)
    end
end

function VGA.SettingsWindow.render_anew()
    local chosen = settings and VGA.PagedWindow.read_page(settings)
    if settings then settings:Hide() end
    settings = nil
    VGA.SettingsWindow.render({ key = chosen or "general" })
end

function VGA.SettingsWindow.render(plan)
    local key = plan and plan.key
    if not settings then
        create_settings()
        settings:SetPoint("TOP", UIParent, "TOP", 0, -math.floor(UIParent:GetHeight() * FROM_TOP))
        VGA.SettingsWindow.update()
    end
    settings:Show()
    for _, name in ipairs(settings.order) do
        if name == (key or VGA.PagedWindow.read_page(settings)) then VGA.PagedWindow.update(settings, { page = name }) end
    end
end

SLASH_LIBVGA1 = "/vga"
local function update_from_command(message)
    if (message or ""):lower():match("^%s*edit") then
        VGA.Place.update_edit({ on = not VGA.Place.check_editing(), own = true })
    elseif (message or ""):lower():match("^%s*overlap") then
        VGA.Overlaps.render()
    elseif (message or ""):lower():match("^%s*toast") then
        VGA.ToastSample.render({ word = (message or ""):lower():match("^%s*toast%s+(%a+)") })
    elseif (message or ""):lower():match("^%s*outline") then
        VGA.Settings.write("plate_outline", VGA.Settings.read("plate_outline") == "light" and "thick" or "light")
    else
        VGA.SettingsWindow.render()
    end
end
SlashCmdList.LIBVGA = update_from_command
