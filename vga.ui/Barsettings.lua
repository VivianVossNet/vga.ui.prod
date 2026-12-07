-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: The settings' tab »Leisten« as the accepted drafts order it (manual/view/vga-settings.html, vga-settings-one.html): the form as three picture tiles - Eine Reihe, Zwei Reihen, Frei -, under Eine Reihe the number of bars; a row 1 to 8 choosing a bar, and beneath it, in a fieldset named after it, that bar's own settings - Anzeigen, Tasten je Reihe as pictures of the shape, Größe, Hintergrund -, what the form fixes for bars 1 to 3 greyed with its fixed value; under Frei the game menu and the bag bar as widgets; a bar's gold corner choosing it. Its settings rows with a popup, pictures or a slider are LibVGA's (VGA.Row.create_popup, VGA.Row.create_pictures, VGA.Row.create_slider, K0872). The form's last rows switch the emote bar on or off, on by default (»Emote-Leiste«, K1071), and, in the free form only, the stance and work bars (»Haltungsleiste«, »Arbeitsleiste«, K1073). Beneath the totem bar's switch the totem bar's form, in every form of the bars: »Aufklappen«, by default, or »Nebeneinander« (K1257). Beneath the emote bar's switch »Neuen Rang einsetzen«, on by default: a learnt spell's newest rank put on the bars by itself (vga.ui/Newrank.lua, K1268); the same switch stands on Komfort, and turning either turns both (VGA.SettingsWindow.read_shared_row and write_shared_switch, K1269, K1272).

-- {K1272} {K1269} {K1268} {K1257} {K1198} {K1175} {K1163} {K1159} {K1154} {K1134} {K1130} {K1129} {K1073} {K1071} {K0872} {K0382} {K0383} {K0384} {K0385}

local _, addon = ...
local VGA = LibVGA
local FORMS = { "one", "two", "loose" }
local SIZES = { "small", "normal", "large" }
local FORM_BOX = { 96, 40 }
local FORM_PICTURES = {
    { { 4, 16, 28, 9 }, { 34, 16, 28, 9 }, { 64, 16, 28, 9 } },
    { { 10, 6, 36, 9 }, { 50, 6, 36, 9 }, { 18, 24, 60, 10 } },
    { { 6, 4, 18, 18 }, { 34, 22, 40, 9 }, { 80, 6, 10, 28 } },
}
local SHAPE_BOX = { 18, 14 }
local SHAPES = {
    { { 0, 5, 18, 4 } },
    { { 1, 2, 16, 4 }, { 1, 8, 16, 4 } },
    { { 3, 1, 12, 3 }, { 3, 5.5, 12, 3 }, { 3, 10, 12, 3 } },
    { { 5, 0, 8, 14 } },
    { { 6, 0, 6, 14 } },
    { { 8, 0, 2, 14 } },
}
local WAYS = { "right", "left", "up", "down" }
local WAY_PICTURES = {
    { { 2, 6, 10, 2 }, { 10, 3, 2, 8 }, { 12, 4, 2, 6 }, { 14, 5, 2, 4 }, { 16, 6, 2, 2 } },
    { { 6, 6, 10, 2 }, { 6, 3, 2, 8 }, { 4, 4, 2, 6 }, { 2, 5, 2, 4 }, { 0, 6, 2, 2 } },
    { { 8, 5, 2, 8 }, { 5, 4, 8, 2 }, { 6, 3, 6, 1 }, { 7, 2, 4, 1 }, { 8, 1, 2, 1 } },
    { { 8, 1, 2, 8 }, { 5, 8, 8, 2 }, { 6, 10, 6, 1 }, { 7, 11, 4, 1 }, { 8, 12, 2, 1 } },
}
local page

local function read_form_index()
    if addon.bars.read_loose() then return 3 end
    return addon.bars.read_one_row() and 1 or 2
end

local function read_ground_key(index)
    if addon.bars.check_free(index) then return "bar" .. index end
    return "mainbar"
end

local function read_place(list, wanted)
    for place, value in ipairs(list) do
        if value == wanted then return place end
    end
    return 1
end

local function update_bar_rows()
    local index, texts = page.selected, VGA.TEXTS
    local free = addon.bars.check_free(index)
    local fixed_show = not addon.bars.read_loose() and index < addon.bars.always_free
    VGA.Row.update(page.bar_heading, { label = string.format(texts.bar_name, index) })
    VGA.Switch.update(page.show.control, { on = addon.bars.read_shown(index) and true or false })
    VGA.PictureChoice.update(page.keys.control, { chosen = read_place(addon.bars.columns, addon.bars.read_columns(index)) })
    local _, size = VGA.Scale.read_size_step("bar" .. index)
    VGA.Choice.update(page.size.control, { chosen = free and read_place(SIZES, size) or 2 })
    local key = read_ground_key(index)
    VGA.Slider.update(page.ground.control, { like = not VGA.Settings.check_ground_own(key) and texts.like_all or false, value = VGA.Settings.read_ground(key) })
    VGA.Row.update(page.show, { enabled = not fixed_show })
    VGA.Row.update(page.keys, { enabled = free })
    VGA.Row.update(page.size, { enabled = free })
end

local function update_selected(index)
    page.selected = index
    VGA.Choice.update(page.picker.control, { chosen = index })
    update_bar_rows()
    VGA.SettingsWindow.update()
end

local function render_selected(_, index)
    update_selected(index)
end

local function write_shown(_, on)
    VGA.Settings.write_store("bars_shown", page.selected, on)
    VGA.Module.update_all()
    addon.update_bar_bindings()
end

local function write_columns(_, place)
    VGA.Settings.write_store("loose_columns", page.selected, addon.bars.columns[place])
    VGA.Module.update_all()
end

local function write_size(_, place)
    VGA.Scale.write_size_step("bar" .. page.selected, SIZES[place])
end

local function write_ground(_, value)
    VGA.Slider.update(page.ground.control, { like = false })
    VGA.Settings.write_ground(read_ground_key(page.selected), value)
end

local function write_ground_reset()
    VGA.Settings.write_ground(read_ground_key(page.selected), nil)
    update_bar_rows()
    VGA.Module.update_all()
end

local function write_form(_, index)
    VGA.Settings.write("mainbar_form", FORMS[index])
    addon.update_bar_bindings()
    update_bar_rows()
end

local function write_count(_, index)
    VGA.Settings.write("mainbar_count", index == 1 and "two" or "three")
    addon.update_bar_bindings()
    update_bar_rows()
end

local END_KINDS = { "gryphon", "dragon", "wolf", "bear", "lion", "raptor", "knight" }

local function create_end_row(texts, title, key)
    local items = {}
    for index, kind in ipairs(END_KINDS) do items[index] = { kind, texts[kind] } end
    local function write_end(_, value)
        VGA.Settings.write(key, value)
    end
    local row = VGA.Row.create(page, { label = title, control = VGA.Popup, plan = { sections = { { items = items } }, value = VGA.Settings.read(key), on_choose = write_end } })
    return row
end

local function read_off(on)
    if on then return nil end
    return false
end

local function write_menu_icons(_, index)
    VGA.Settings.write("menu_icons", index == 2 and "ours" or "game")
end

local function write_emote_bar(_, on)
    VGA.Settings.write("emote_bar", read_off(on))
    if addon.update_emote_bar then addon.update_emote_bar() end
end

local function create_bar_switch(label, key)
    local function write_bar_shown(_, on)
        VGA.Settings.write(key, read_off(on))
    end
    return VGA.Row.create(page, { label = label, when = addon.bars.read_loose, control = VGA.Switch, plan = { on = VGA.Settings.read(key), on_change = write_bar_shown } })
end

local function write_totem_form(_, index)
    VGA.Settings.write("totembar_form", index == 2 and "side" or "open")
end

local function create_way_row(title, key)
    local shapes = {}
    for place, rects in ipairs(WAY_PICTURES) do shapes[place] = { box = SHAPE_BOX, rects = rects } end
    local function write_way(_, place)
        VGA.Settings.write(key, WAYS[place])
    end
    return VGA.Row.create(page, { label = VGA.TEXTS.direction .. " · " .. title, when = addon.bars.read_loose, control = VGA.PictureChoice, plan = { items = shapes, chosen = read_place(WAYS, VGA.Settings.read(key)), on_choose = write_way, kind = "shape" } })
end

local function create_way_rows(texts)
    return { create_way_row(texts.stance_bar, "stancebar_way"), create_way_row(texts.totem_bar, "totembar_way"), create_way_row(texts.pet_bar, "petbar_way"), create_way_row(texts.emote_bar, "emotebar_way"), create_way_row(texts.work_bar, "workbar_way") }
end

local function create_form_rows(texts)
    local labels, pictures = { texts.one_row, texts.two_rows, texts.free }, {}
    for index, rects in ipairs(FORM_PICTURES) do pictures[index] = { box = FORM_BOX, rects = rects, label = labels[index] } end
    local form = VGA.Row.create(page, { label = "", kind = "wide", control = VGA.PictureChoice, plan = { items = pictures, chosen = read_form_index(), on_choose = write_form, kind = "tile" } })
    page.count = VGA.Row.create(page, { label = texts.bars, when = addon.bars.read_one_row, control = VGA.Choice, plan = { labels = { texts.count_two, texts.count_three }, chosen = VGA.Settings.read("mainbar_count") == "two" and 1 or 2, on_choose = write_count } })
    page.end_left = create_end_row(texts, texts.end_left, "bar_end_left")
    page.end_right = create_end_row(texts, texts.end_right, "bar_end_right")
    page.menu_icons = VGA.Row.create(page, { label = texts.menu_icons, control = VGA.Choice, plan = { labels = { texts.game_pictures, texts.vga_icons }, chosen = VGA.Settings.read("menu_icons") == "ours" and 2 or 1, on_choose = write_menu_icons } })
    page.emotes = VGA.Row.create(page, { label = texts.emote_bar, control = VGA.Switch, plan = { on = VGA.Settings.read("emote_bar"), on_change = write_emote_bar } })
    page.new_rank = VGA.Row.create(page, VGA.SettingsWindow.read_shared_row("new_rank"))
    page.stances = create_bar_switch(texts.stance_bar, "stancebar_shown")
    page.totems = create_bar_switch(texts.totem_bar, "totembar_shown")
    page.totem_form = VGA.Row.create(page, { label = texts.totem_form, control = VGA.Choice, plan = { labels = { texts.totems_open, texts.totems_side }, chosen = VGA.Settings.read("totembar_form") == "side" and 2 or 1, on_choose = write_totem_form } })
    page.works = create_bar_switch(texts.work_bar, "workbar_shown")
    local rows = { form, page.count, page.end_left, page.end_right, page.menu_icons, page.emotes, page.new_rank, page.stances, page.totems, page.totem_form, page.works }
    for _, row in ipairs(create_way_rows(texts)) do rows[#rows + 1] = row end
    local heading = VGA.Row.create(page, { label = texts.form, kind = "heading", members = rows })
    local all = { heading }
    for _, row in ipairs(rows) do all[#all + 1] = row end
    return all
end

local function create_bar_rows(texts)
    local numbers, shapes = {}, {}
    for index = 1, addon.bars.count do numbers[index] = tostring(index) end
    for place in ipairs(addon.bars.columns) do shapes[place] = { box = SHAPE_BOX, rects = SHAPES[place] } end
    page.picker = VGA.Row.create(page, { label = texts.bar, control = VGA.Choice, plan = { labels = numbers, chosen = 1, on_choose = render_selected } })
    page.show = VGA.Row.create(page, { label = texts.show, control = VGA.Switch, plan = { on = true, on_change = write_shown } })
    page.keys = VGA.Row.create(page, { label = texts.keys_per_row, control = VGA.PictureChoice, plan = { items = shapes, chosen = 1, on_choose = write_columns, kind = "shape" } })
    page.size = VGA.Row.create(page, { label = texts.size, control = VGA.Choice, plan = { labels = { texts.small, texts.medium, texts.large }, chosen = 2, on_choose = write_size } })
    page.ground = VGA.Row.create(page, { label = texts.background, control = VGA.Slider, plan = { stops = VGA.Settings.KEYS.ground.stops, value = VGA.Settings.read_ground(), on_change = write_ground, on_settle = VGA.Module.update_all, on_reset = write_ground_reset } })
    page.bar_heading = VGA.Row.create(page, { label = "", kind = "heading", members = { page.show, page.keys, page.size, page.ground } })
    return { page.picker, page.bar_heading, page.show, page.keys, page.size, page.ground }
end

local function render_bar_opened(key)
    update_selected(tonumber(key:match("%d+")) or 1)
end

local function read_bar_places()
    local places = { { key = "mainbar", row = page.bar_heading, on_open = render_bar_opened } }
    for index = 1, addon.bars.count do
        places[#places + 1] = { key = "bar" .. index, row = page.bar_heading, on_open = render_bar_opened }
    end
    return places
end

function addon.create_bars_page(built)
    page = built
    page.selected = 1
    local texts = VGA.TEXTS
    page.rows = {}
    for _, group in ipairs({ create_form_rows(texts), create_bar_rows(texts) }) do
        for _, row in ipairs(group) do page.rows[#page.rows + 1] = row end
    end
    for _, row in ipairs(VGA.WidgetRows.create(page, { page_key = "mainbar", places = read_bar_places(), entries = {
        { key = "menu", title = texts.game_menu, sized = true, when = addon.bars.read_loose },
        { key = "bags", title = texts.bags, sized = true, when = addon.bars.read_loose },
    } })) do page.rows[#page.rows + 1] = row end
    update_bar_rows()
end
