-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's damage meter as the accepted draft draws variant A (manual/view/vga-meter.html, K0721): one widget in the quest tracker's look - its ground, its gold corner, LibVGA's widget head (VGA.Frame.create, K0791) with the mark, the chosen type in the tracker's gold and at the right the fight with its time -, beneath it a row per player as a bar in the class's colour, the raid cell's gradient darkened to 55 and 45 per cent, rank, name, amount and, quieter, the second figure; the own row with the gold edge at the left and its rank in gold; alone, the player's own spells beneath the own row; a pet as a row of its own beneath its owner, in the spell row's look with the game's pet picture, its name and the sum of its damage, the owner's row keeping the game's sum (K1356, Meterpets.lua) - alone, among the own spells by the height of its damage (K1358); more players than rows, the own row added with its real rank behind a dotted line, the wheel scrolling, a foot naming how many and the total. The figures come from the game's own meter, C_DamageMeter: plain they are written short - whole below 10 000, three places with k or M above -, secret in an instance's fight they are handed to the game as they come. It can be switched off whole, at the head of its page (K0734). No menu of its own: the head's words and the gold corner open the meter's page of the one settings dialog - type and fight as pop-up menus, rows, the second figure, what it does out of combat, its widget row, and »Alle Kämpfe löschen …«. It starts in the screen's top left corner, 8 draft pixels from the top and from the left, at the small size until another is chosen (K0732). The game's own meter window is hidden and kept hidden whenever the game shows it again; its data still come (K0722). Its settings rows with a popup are LibVGA's (VGA.Row.create_popup, K0872). It is 260 draft pixels wide, 40 more than first, so long spell names stand clear of the figures; one still too long ends in »…« (K1107).

-- {K1358} {K1356} {K1163} {K1160} {K1159} {K1147} {K1146} {K1133} {K1129} {K1107} {K0872} {K0829} {K0817} {K0799} {K0791} {K0789} {K0721} {K0722} {K0732} {K0734}

local _, addon = ...
local VGA = LibVGA
VGA.Settings.create({ key = "meter_type", default = "damage" })
VGA.Settings.create({ key = "meter_rows", default = 8 })
VGA.Settings.create({ key = "meter_fight", default = "current" })
VGA.Settings.create({ key = "meter_second", default = "per_second" })
VGA.Settings.create({ key = "meter_idle", default = "show" })
VGA.Settings.create({ key = "meter_shown", default = "on" })
local colours = VGA.COLOURS
local WIDTH = 260
local ROW = 18
local SPELL_ROW = 16
local ROW_GAP = 2
local SIDE = 6
local RANK = 14
local SECOND = 34
local AMOUNT_SAMPLE = "88,88 M"
local CELL_GAP = 6
local ICON = 12
local EDGE = 2
local ROWS_LEAST, ROWS_MOST = 3, 15
local BAR_LEFT, BAR_RIGHT = 0.55, 0.45
local SPELL_LEFT, SPELL_RIGHT = 0.38, 0.30
local FAINT = 0.5
local PET_PICTURE = "Interface\\Icons\\Ability_Hunter_BeastCall"
local REFRESH = 0.5
local GOLD_RANK = VGA.COLOURS.gold_text
local SECOND_INK = { 0.839, 0.824, 0.792 }
local ROW_GROUND = { 0.031, 0.035, 0.043 }
local CUT = { 1, 1, 1, 0.19 }
local SESSIONS = { current = 1, overall = 0 }
local TYPES = {
    { key = "damage", enum = "DamageDone" }, { key = "healing", enum = "HealingDone" }, { key = "absorbs", enum = "Absorbs" },
    { key = "taken", enum = "DamageTaken" }, { key = "avoidable", enum = "AvoidableDamageTaken" }, { key = "deaths", enum = "Deaths" },
    { key = "interrupts", enum = "Interrupts" }, { key = "dispels", enum = "Dispels" }, { key = "enemy", enum = "EnemyDamageTaken" },
}
local NO_PER_SECOND = { deaths = true, interrupts = true, dispels = true }
local meter
VGA.Scale.create({ key = "meter", default = "small" })

local function read_type_entry()
    for _, entry in ipairs(TYPES) do
        if entry.key == VGA.Settings.read("meter_type") then return entry end
    end
    return TYPES[1]
end

local function read_type_number(entry)
    local kinds = Enum and Enum.DamageMeterType
    return kinds and kinds[entry.enum] or 0
end

local function read_rows_wanted()
    return math.max(ROWS_LEAST, math.min(ROWS_MOST, VGA.Settings.read("meter_rows")))
end

local function check_secret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

local function read_clock(seconds)
    if type(seconds) ~= "number" or check_secret(seconds) then return "" end
    local whole = math.floor(seconds + 0.5)
    return string.format("%d:%02d", math.floor(whole / 60), whole % 60)
end

local function render_decimal(format, value)
    return (string.format(format, value):gsub("%.", DECIMAL_SEPERATOR or "."))
end

function addon.render_meter_amount(value)
    if value < 10000 then
        local text = tostring(math.floor(value + 0.5))
        return (text:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", ""))
    end
    if value < 1000000 then
        local thousands = value / 1000
        return (thousands < 100 and render_decimal("%.1f", thousands) or tostring(math.floor(thousands + 0.5))) .. " k"
    end
    local millions = value / 1000000
    if millions < 10 then return render_decimal("%.2f", millions) .. " M" end
    return (millions < 100 and render_decimal("%.1f", millions) or tostring(math.floor(millions + 0.5))) .. " M"
end

local function update_secret_text(text, value)
    if AbbreviateNumbers and pcall(text.SetFormattedText, text, "%s", AbbreviateNumbers(value)) then return end
    if not pcall(text.SetFormattedText, text, "%s", value) then text:SetText("") end
end

local function update_amount_text(text, value)
    if check_secret(value) then return update_secret_text(text, value) end
    text:SetText(addon.render_meter_amount(value or 0))
end

local function read_available()
    return C_DamageMeter.GetAvailableCombatSessions and C_DamageMeter.GetAvailableCombatSessions() or {}
end

local function read_chosen_session()
    local chosen = VGA.Settings.read("meter_fight")
    if type(chosen) ~= "number" then return nil, chosen end
    for _, session in ipairs(read_available()) do
        if session.sessionID == chosen then return session, chosen end
    end
    return nil, "current"
end

local function read_session()
    local kind = read_type_number(read_type_entry())
    local held, chosen = read_chosen_session()
    if held then return C_DamageMeter.GetCombatSessionFromID(held.sessionID, kind), held end
    return C_DamageMeter.GetCombatSessionFromType(SESSIONS[chosen] or SESSIONS.current, kind), nil
end

local function read_fight_word(held)
    local texts = VGA.TEXTS
    if held then return held.name .. " " .. read_clock(held.durationSeconds) end
    local chosen = VGA.Settings.read("meter_fight")
    local sessions = Enum and Enum.DamageMeterSessionType
    if chosen == "overall" then
        return texts.meter_overall .. " " .. read_clock(C_DamageMeter.GetSessionDurationSeconds(sessions and sessions.Overall or SESSIONS.overall))
    end
    return texts.meter_current .. " " .. read_clock(C_DamageMeter.GetSessionDurationSeconds(sessions and sessions.Current or SESSIONS.current))
end

local function read_class_colour(class)
    local colour = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if colour then return { colour.r, colour.g, colour.b } end
    return colours.quiet
end

local function create_meter_row(parent)
    local row = CreateFrame("Frame", nil, parent)
    row.ground = row:CreateTexture(nil, "BACKGROUND")
    row.ground:SetAllPoints()
    row.ground:SetColorTexture(ROW_GROUND[1], ROW_GROUND[2], ROW_GROUND[3], 0.6)
    row.bar = VGA.Bar.create(row, { kind = "tapped" })
    row.bar:SetAllPoints()
    row.edge = row:CreateTexture(nil, "OVERLAY", nil, 2)
    row.edge:SetColorTexture(colours.gold[1], colours.gold[2], colours.gold[3], 1)
    row.icon = row.bar:CreateTexture(nil, "OVERLAY")
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.rank = VGA.Text.create(row.bar, { kind = "figures_small", colour = colours.quiet })
    row.rank:SetJustifyH("RIGHT")
    row.name = VGA.Text.create(row.bar, { kind = "caption", colour = colours.ink })
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)
    row.amount = VGA.Text.create(row.bar, { kind = "figures_caption", colour = colours.ink })
    row.amount:SetJustifyH("RIGHT")
    row.second = VGA.Text.create(row.bar, { kind = "figures_small", colour = SECOND_INK })
    row.second:SetJustifyH("RIGHT")
    for _, text in ipairs({ row.rank, row.name, row.amount, row.second }) do text:SetDrawLayer("OVERLAY", 7) end
    return row
end

local function read_row(index)
    meter.rows[index] = meter.rows[index] or create_meter_row(meter.list)
    return meter.rows[index]
end

local function update_row_layout(row, spell)
    local draft = VGA.Scale.read_draft_size
    local height = VGA.Scale.read_whole_pixels(draft(spell and SPELL_ROW or ROW), row)
    row:SetSize(draft(WIDTH - 2 * SIDE), height)
    VGA.Bar.update(row.bar, { radius = draft(3) })
    row.rank:SetFontObject(VGA.Face.read_frame_font("figures_small"))
    row.name:SetFontObject(VGA.Face.read_frame_font("caption"))
    row.amount:SetFontObject(VGA.Face.read_frame_font("figures_caption"))
    row.second:SetFontObject(VGA.Face.read_frame_font("figures_small"))
    row.name:SetTextColor(unpack(colours.ink))
    row.amount:SetTextColor(unpack(colours.ink))
    row.second:SetTextColor(unpack(SECOND_INK))
    row.rank:SetWidth(draft(RANK))
    row.icon:SetSize(draft(ICON), draft(ICON))
    row.second:SetWidth(draft(SECOND))
    local amount = { pixels = math.ceil(VGA.Text.read_sample_width(VGA.Face.read_frame_font("figures_caption"), AMOUNT_SAMPLE)) }
    row.grid = row.grid or VGA.Grid.create(row, { columns = { RANK, "rest", amount, SECOND }, gap = CELL_GAP, padding = { 0, SIDE, 0, 4 }, x = { "left", "left", "right", "right" }, cut = { [2] = true } })
    VGA.Grid.update(row.grid, { columns = { RANK, "rest", amount, SECOND }, row = spell and SPELL_ROW or ROW, rows = { { { row.rank, { row.icon, "right" } }, row.name, row.amount, row.second } }, width = (draft(WIDTH - 2 * SIDE)) or false, start = 0 })
    row.edge:ClearAllPoints()
    row.edge:SetPoint("TOPLEFT")
    row.edge:SetPoint("BOTTOMLEFT")
    row.edge:SetWidth(draft(EDGE))
    return height
end

local function update_second_text(row, entry, board)
    local chosen, kind = VGA.Settings.read("meter_second"), read_type_entry().key
    if chosen == "none" or (chosen == "per_second" and NO_PER_SECOND[kind]) then return row.second:SetText("") end
    if chosen == "per_second" then return update_amount_text(row.second, entry.amountPerSecond) end
    if board.secret or not (board.total and board.total > 0) then return row.second:SetText("") end
    row.second:SetText(math.floor(entry.totalAmount / board.total * 100 + 0.5) .. " %")
end

local function update_row_values(row, entry, board)
    row.bar:SetMinMaxValues(0, board.secret and board.most or math.max(board.most or 0, 1))
    row.bar:SetValue(entry.totalAmount)
    update_amount_text(row.amount, entry.totalAmount)
    update_second_text(row, entry, board)
end

local function update_source_row(row, entry, rank, board)
    update_row_layout(row, false)
    local colour = read_class_colour(entry.classFilename)
    VGA.Bar.update(row.bar, { shade = { colour = colour, left = BAR_LEFT, right = BAR_RIGHT } })
    row.icon:Hide()
    row.rank:Show()
    row.rank:SetText(rank)
    row.rank:SetTextColor(unpack(entry.isLocalPlayer and GOLD_RANK or colours.quiet))
    row.edge:SetShown(entry.isLocalPlayer == true)
    row.name:SetText(entry.name or "")
    update_row_values(row, entry, board)
end

local function update_spell_row(row, spell, board, colour)
    update_row_layout(row, true)
    VGA.Bar.update(row.bar, { shade = { colour = colour, left = SPELL_LEFT, right = SPELL_RIGHT } })
    row.rank:Hide()
    row.edge:Hide()
    row.icon:SetTexture(spell.picture or C_Spell.GetSpellTexture(spell.spellID))
    row.icon:Show()
    row.name:SetText(spell.name or C_Spell.GetSpellName(spell.spellID) or "")
    update_row_values(row, spell, board)
end

local function read_own_index(sources)
    for index, entry in ipairs(sources) do
        if entry.isLocalPlayer then return index end
    end
    return nil
end

local function read_board()
    local session, held = read_session()
    local sources = session and session.combatSources or {}
    local board = { sources = sources, most = session and session.maxAmount, total = session and session.totalAmount, held = held }
    board.secret = check_secret(board.total) or check_secret(board.most)
    board.own = read_own_index(sources)
    return board
end

local function read_source_spells(board, entry)
    local guid = entry.isLocalPlayer and UnitGUID and UnitGUID("player") or entry.sourceGUID
    if board.secret or guid == nil or check_secret(guid) then return {} end
    local kind = read_type_number(read_type_entry())
    local found
    if board.held then
        found = C_DamageMeter.GetCombatSessionSourceFromID(board.held.sessionID, kind, guid)
    else
        found = C_DamageMeter.GetCombatSessionSourceFromType(SESSIONS[VGA.Settings.read("meter_fight")] or SESSIONS.current, kind, guid)
    end
    return found and found.combatSpells or {}
end

local function update_placed(laid, part, height)
    part:ClearAllPoints()
    part:SetPoint("TOPLEFT", meter.list, "TOPLEFT", 0, -laid.top)
    part:Show()
    laid.top = laid.top + height + laid.gap
end

local function read_next_row(laid)
    laid.shown = laid.shown + 1
    return read_row(laid.shown)
end

local function update_under_rows(laid, entry, parts, most)
    local colour, own = read_class_colour(entry.classFilename), { most = entry.totalAmount, total = entry.totalAmount }
    for index = 1, math.min(#parts, most) do
        local row = read_next_row(laid)
        update_spell_row(row, parts[index], own, colour)
        update_placed(laid, row, row:GetHeight())
    end
end

local function check_alone(board)
    return #board.sources == 1 and board.own == 1
end

local function update_pet_rows(laid, board, entry)
    local spells = read_source_spells(board, entry)
    local pets, rest = addon.read_meter_pets(spells)
    for _, pet in ipairs(pets) do pet.picture = PET_PICTURE end
    if not check_alone(board) then return update_under_rows(laid, entry, pets, #pets) end
    board.own_parts = addon.read_meter_ranked(pets, rest)
    addon.write_meter_measure(spells)
end

local function update_spell_rows(laid, board, wanted)
    if not check_alone(board) then return end
    update_under_rows(laid, board.sources[1], board.own_parts or {}, wanted - 1)
end

local function update_own_pinned(laid, board, wanted)
    local own = board.own
    local outside = own ~= nil and (own <= meter.offset or own > meter.offset + wanted)
    meter.cut:SetShown(outside)
    if not outside then return end
    meter.cut:SetSize(VGA.Scale.read_draft_size(WIDTH - 2 * SIDE), 1)
    update_placed(laid, meter.cut, VGA.Scale.read_whole_pixels(1, meter.list))
    local row = read_next_row(laid)
    update_source_row(row, board.sources[own], own, board)
    update_placed(laid, row, row:GetHeight())
end

local function update_list_rows(board)
    local wanted, sources = read_rows_wanted(), board.sources
    meter.offset = math.max(0, math.min(meter.offset or 0, #sources - wanted))
    local laid = { shown = 0, top = 0, gap = VGA.Scale.read_whole_pixels(VGA.Scale.read_draft_size(ROW_GAP), meter.list) }
    for index = meter.offset + 1, math.min(#sources, meter.offset + wanted) do
        local row = read_next_row(laid)
        update_source_row(row, sources[index], index, board)
        update_placed(laid, row, row:GetHeight())
        update_pet_rows(laid, board, sources[index])
    end
    update_spell_rows(laid, board, wanted)
    update_own_pinned(laid, board, wanted)
    for index = laid.shown + 1, #meter.rows do meter.rows[index]:Hide() end
    return math.max(0, laid.top - laid.gap)
end

local function update_cut_line()
    local dots = meter.cut.dots
    local step, width = 5, VGA.Scale.read_draft_size(WIDTH - 2 * SIDE)
    for index = 1, math.floor(width / step) do
        dots[index] = dots[index] or meter.cut:CreateTexture(nil, "ARTWORK")
        dots[index]:SetColorTexture(unpack(CUT))
        dots[index]:SetSize(2, 1)
        dots[index]:ClearAllPoints()
        dots[index]:SetPoint("LEFT", meter.cut, "LEFT", (index - 1) * step, 0)
    end
end

local function update_head(board)
    local title = VGA.TEXTS["meter_" .. read_type_entry().key]
    VGA.Frame.update(meter, { title = title, note = read_fight_word(board.held), width = VGA.Scale.read_draft_size(WIDTH) })
    local height = VGA.Frame.read_head_height(meter)
    meter.opener:ClearAllPoints()
    meter.opener:SetPoint("TOPLEFT", meter.mark, "TOPLEFT")
    meter.opener:SetPoint("BOTTOMRIGHT", meter.note, "BOTTOMRIGHT")
    return height
end

local function update_foot(board)
    local shown = #board.sources > read_rows_wanted()
    VGA.Frame.update(meter, { foot_note = shown and string.format(VGA.TEXTS.meter_players, #board.sources) or false })
    local height = VGA.Frame.read_foot_height(meter)
    if shown then update_amount_text(meter.foot_figure, board.total) end
    return height
end

local function check_meter_off()
    return VGA.Settings.read("meter_shown") == "off"
end

local function update_shown()
    if check_meter_off() then return meter:Hide() end
    local idle = VGA.Settings.read("meter_idle")
    local fighting = InCombatLockdown() or (UnitAffectingCombat and UnitAffectingCombat("player"))
    meter:SetShown(fighting or idle ~= "hide")
    meter:SetAlpha((fighting or idle ~= "faint") and 1 or FAINT)
end

local function update_meter()
    if not meter then return end
    meter:SetScale(VGA.Scale.read_size_step("meter"))
    VGA.Frame.update(meter)
    update_shown()
    if check_meter_off() then return end
    local board = read_board()
    local head = update_head(board)
    local draft = VGA.Scale.read_draft_size
    meter.list:ClearAllPoints()
    meter.list:SetPoint("TOPLEFT", meter, "TOPLEFT", draft(SIDE), -VGA.Scale.read_whole_pixels(head, meter))
    meter.list:SetSize(draft(WIDTH - 2 * SIDE), 1)
    update_cut_line()
    local list = update_list_rows(board)
    local foot = update_foot(board)
    meter:SetSize(draft(WIDTH), head + list + foot + draft(8))
    meter.dirty = false
end

local function update_wheel(_, delta)
    meter.offset = (meter.offset or 0) - delta
    update_meter()
end

local function render_meter_page()
    VGA.Safely.update("options", VGA.WidgetRows.render, { key = "meter" })
end

local function write_rows(stepper, step)
    VGA.Settings.write("meter_rows", math.max(ROWS_LEAST, math.min(ROWS_MOST, read_rows_wanted() + step)))
    VGA.Stepper.update(stepper, { number = VGA.Settings.read("meter_rows") })
    update_meter()
end

local function read_type_items(keys)
    local items = {}
    for index, key in ipairs(keys) do items[index] = { key, VGA.TEXTS["meter_" .. key] } end
    return items
end

local function read_type_sections()
    local texts = VGA.TEXTS
    return {
        { title = texts.meter_performance, items = read_type_items({ "damage", "healing", "absorbs" }) },
        { title = texts.meter_survival, items = read_type_items({ "taken", "avoidable", "deaths" }) },
        { title = texts.meter_support, items = read_type_items({ "interrupts", "dispels" }) },
        { title = texts.meter_enemies, items = read_type_items({ "enemy" }) },
    }
end

local function read_fight_sections()
    local texts = VGA.TEXTS
    local recent = {}
    for _, session in ipairs(read_available()) do
        recent[#recent + 1] = { session.sessionID, session.name .. " · " .. read_clock(session.durationSeconds) }
    end
    local sections = { { items = { { "current", texts.meter_current }, { "overall", texts.meter_overall } } } }
    if #recent > 0 then sections[2] = { title = texts.meter_recent, items = recent } end
    return sections
end

local function update_fight_choices(page)
    local held, chosen = read_chosen_session()
    VGA.Popup.update(page.fight.control, { sections = read_fight_sections(), value = held and held.sessionID or chosen })
end

local function update_fights_cleared()
    C_DamageMeter.ResetAllCombatSessions()
    VGA.Settings.write("meter_fight", "current")
    update_meter()
end

local function write_meter_setting(key, value)
    VGA.Settings.write(key, value)
    meter.offset = 0
    update_meter()
end

local function write_meter_type(_, value)
    write_meter_setting("meter_type", value)
end

local function write_meter_fight(_, value)
    write_meter_setting("meter_fight", value)
end

local function create_index_row(page, word, key, values, labels)
    local chosen = 1
    for index, value in ipairs(values) do
        if value == VGA.Settings.read(key) then chosen = index end
    end
    local function write_index(_, index) write_meter_setting(key, values[index]) end
    return VGA.Row.create(page, { label = word, control = VGA.Choice, plan = { labels = labels, chosen = chosen, on_choose = write_index } })
end

local function write_meter_shown(_, on)
    VGA.Settings.write("meter_shown", not on and "off" or nil)
    update_meter()
end

local function create_meter_page(page)
    local texts = VGA.TEXTS
    local shown = VGA.Row.create(page, { label = texts.meter, control = VGA.Switch, plan = { on = not check_meter_off(), on_change = write_meter_shown } })
    local kind = VGA.Row.create(page, { label = texts.meter_type, control = VGA.Popup, plan = { sections = read_type_sections(), value = VGA.Settings.read("meter_type"), on_choose = write_meter_type } })
    page.fight = VGA.Row.create(page, { label = texts.meter_fight, control = VGA.Popup, plan = { sections = read_fight_sections(), value = VGA.Settings.read("meter_fight"), on_choose = write_meter_fight } })
    local rows = VGA.Row.create(page, { label = texts.meter_rows, control = VGA.Stepper, plan = { on_step = write_rows, number = read_rows_wanted() } })
    page.rows = {
        shown, kind, page.fight, rows,
        create_index_row(page, texts.meter_second, "meter_second", { "per_second", "share", "none" }, { texts.meter_per_second, texts.meter_share, texts.meter_none }),
        create_index_row(page, texts.meter_idle, "meter_idle", { "show", "faint", "hide" }, { texts.meter_show, texts.meter_faint, texts.meter_hide }),
    }
    for _, row in ipairs(VGA.WidgetRows.create(page, { page_key = "meter", entries = { { key = "meter", title = texts.meter, sized = true } } })) do page.rows[#page.rows + 1] = row end
    local clear = VGA.Button.create(page, { ask = texts.meter_clear_sure, words = texts.meter_clear, kind = "alarm", on_click = update_fights_cleared })
    page.foot = { clear }
    page:SetScript("OnShow", update_fight_choices)
end

local function update_marked()
    if meter then meter.dirty = true end
end

local function update_ticked()
    if not meter then return end
    if meter.dirty or InCombatLockdown() then update_meter() end
end

local function update_game_meter_hidden(frame)
    frame:Hide()
end

local function delete_game_meter()
    if not DamageMeter then return end
    DamageMeter:UnregisterAllEvents()
    DamageMeter:Hide()
    hooksecurefunc(DamageMeter, "Show", update_game_meter_hidden)
    hooksecurefunc(DamageMeter, "SetShown", update_game_meter_hidden)
end

local function create_meter()
    if not C_DamageMeter then return end
    delete_game_meter()
    meter = VGA.Frame.create({ name = "VGADamageMeter", parent = UIParent, head = {}, foot = true })
    meter.corner:SetScript("OnClick", render_meter_page)
    meter.opener = CreateFrame("Button", nil, meter)
    meter.opener:SetScript("OnClick", render_meter_page)
    meter.list = CreateFrame("Frame", nil, meter)
    meter.cut = CreateFrame("Frame", nil, meter.list)
    meter.cut.dots = {}
    meter.rows, meter.offset = {}, 0
    meter:EnableMouseWheel(true)
    meter:SetScript("OnMouseWheel", update_wheel)
    VGA.Place.create(meter, { key = "meter", point = "TOPLEFT", relative = UIParent, x = VGA.Scale.read_draft_size(8), y = -VGA.Scale.read_draft_size(8) })
    VGA.Module.create({ key = "meter", title = VGA.TEXTS.meter, icon = "TabMeter", update = update_meter, tab = create_meter_page })
    C_Timer.NewTicker(REFRESH, function() VGA.Safely.update("meter tick", update_ticked) end)
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "PLAYER_LOGIN", "DAMAGE_METER_COMBAT_SESSION_UPDATED", "DAMAGE_METER_CURRENT_SESSION_UPDATED", "DAMAGE_METER_RESET", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "GROUP_ROSTER_UPDATE" }) do
    pcall(events.RegisterEvent, events, name)
end
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then return VGA.Safely.update("meter", create_meter) end
    if event == "DAMAGE_METER_COMBAT_SESSION_UPDATED" or event == "DAMAGE_METER_CURRENT_SESSION_UPDATED" then return update_marked() end
    VGA.Safely.update("meter " .. event, update_meter)
end)
