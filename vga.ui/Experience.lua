-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: The experience bar as the accepted draft draws it (manual/view/vga-xp.html, V1a): above it the level and the share in the light ink at the left, the rested bonus white at the right, without one a quiet »kein Bonus«, both set in far enough that the gryphons never cover them, after the level and share, in brackets, the time left to the next level, »Stufe 22 · 71 % (~28 m)«, reckoned from the experience of the last fifteen minutes and refreshed every minute or after every fight as the settings say, the brackets left out whole while no time is known; all three to be switched off; then the frame rate, the world latency and the addons' memory, 60 fps · 42 ms · 38 MB - kept only while every two value groups of the line stand at least sixty-four draft pixels apart, dropping first the frame rate, then the latency, then the memory where the room is short; the level, the money, the bags and the rest always stay (addon.update_experience_status, K1076) -, the memory white below 200 MB, yellow from 200 to red at 300 (K0587), and the money with the accepted coins (manual/view/vga-windows.html), each switched on and off, and the bag slots in use of all, »35/40«, yellow with ten or fewer left, orange with fewer than five, red when none is; the row laid as a table of equal columns over the width between the insets - level with its time, values, money and slots together in one column, parted by a small dot as the system values are, »2 · 7/24«, bonus -, the first column's content left-aligned, the last's right-aligned, every middle one's centred, and a column switched off or not needed gone, the others sharing its room; on its own tab of the settings, its colour chosen from the same seven swatches as the reputation bar's - blue, green, silver, violet, gold, orange, bronze -, the player's choice, blue for experience and green for reputation by default, a choice made earlier kept (K0695); the bar the mage's blue by default, without the fine light streaks - any of the seven as the settings say (K0567, K0695) -, its colour darkened a little towards grey while no rested bonus is left, rounded, in a black line, with ten fine divisions, moving like every other bar of LibVGA; the rested bonus, as the game shows it, a fainter underlay of the bar's colour at 0.3 opacity, swept by the bars' slanted shine at the same opacity whenever it grows - resting in a city, an inn or a camp - reaching beyond the fill as far as the bonus goes. While a faction is watched the bar shows its reputation instead, in a colour of its own chosen from three swatches - the hunter's green by default, gold or our orange, never blue -, hatched with light diagonal strokes: »Ruf« with the standing's name and the share at the left, the faction's name at the right, without a time column - or, as the settings say (»Ruf und Erfahrung: Beide«), both at once, each bar half as high, two pixels apart, the experience above with its texts, the reputation beneath (K0549). Laid by the main bar between its rows. Its colour rows are LibVGA's pictures row (VGA.Row.create_pictures, K0872). Its settings name the choice of two bars plainly, »Zwei Balken (Erfahrung und Ruf)«, a switch: on, experience and the watched reputation in two bars; off, the watched reputation in the one bar instead of experience (K0991).

-- {K1159} {K1149} {K1146} {K1129} {K1076} {K0991} {K0872} {K0799} {K0789} {K0782} {K0298} {K0300} {K0375} {K0378} {K0383} {K0388} {K0397} {K0404} {K0428} {K0430} {K0437} {K0451} {K0483} {K0516} {K0519} {K0526} {K0531} {K0549} {K0567} {K0587} {K0695}

local _, addon = ...
local VGA = LibVGA
VGA.Settings.create({ key = "xp_labels", default = "on", lays = "all" })
VGA.Settings.create({ key = "xp_system", default = "on", lays = "all" })
VGA.Settings.create({ key = "xp_money", default = "on", lays = "all" })
VGA.Settings.create({ key = "xp_colour", default = "mage", lays = "all" })
VGA.Settings.create({ key = "reputation_colour", default = "hunter", lays = "all" })
VGA.Settings.create({ key = "xp_both", default = "one", lays = "all" })
VGA.Settings.create({ key = "xp_pace", default = "minute", lays = "all" })
local DIVISIONS = 10
local INSET = 40
local STATUS_ROOM = 64
local SYSTEM_PARTS = 3
local BOTH_GAP = 2
local PURSE_APART = 4
local SHADES = { "mage", "hunter", "silver", "violet", "gold", "orange", "bronze" }
local SWATCHES = { violet = { 0.706, 0.565, 0.945 }, gold = { 0.894, 0.718, 0.314 }, silver = { 0.788, 0.808, 0.839 }, bronze = { 0.753, 0.541, 0.322 }, orange = { 0.941, 0.541, 0.165 }, hunter = { 0.498, 0.69, 0.29 }, mage = { 0.353, 0.604, 0.878 } }
local WINDOW = 900
local MINUTE = 60
local gains = {}
local seen = {}
local LABEL = { 0.914, 0.902, 0.875 }
local HATCH_ALPHA = 0.22
local RESTED_ALPHA = 0.3
local SPENT_GREY = { 0.45, 0.46, 0.48 }
local SPENT_SHARE = 0.35
local WARM = { 1, 0.82, 0.25 }
local ALARM = { 0.93, 0.27, 0.22 }
local ORANGE = { 0.96, 0.55, 0.2 }
local WHITE = { 1, 1, 1 }
local MEMORY_YELLOW = 200
local MEMORY_RED = 300
local MEMORY_EVERY = 10
local memory = { used = 0, read = 0 }

local read_draft = VGA.Scale.read_draft_size

local function create_hatch(bar)
    local hatch = bar:CreateTexture(nil, "ARTWORK", nil, 2)
    hatch:SetTexture(VGA.MEDIA .. "Hatch", "REPEAT", "REPEAT")
    hatch:SetHorizTile(true)
    hatch:SetVertTile(true)
    hatch:SetAllPoints(bar:GetStatusBarTexture())
    hatch:SetAlpha(HATCH_ALPHA)
    return hatch
end

function addon.create_experience(parent)
    local block = CreateFrame("Frame", nil, parent)
    block.level = VGA.Text.create(block, { kind = "figures_body", colour = LABEL })
    block.bonus = VGA.Text.create(block, { kind = "figures_body", colour = LABEL })
    block.system = VGA.Text.create(block, { kind = "figures_body", colour = LABEL })
    block.system:SetJustifyH("CENTER")
    block.purse = CreateFrame("Frame", nil, block)
    block.money = VGA.Money.create(block.purse, { colour = LABEL })
    block.dot = VGA.Text.create(block.purse, { kind = "body", colour = LABEL })
    block.dot:SetText("·")
    block.slots = VGA.Text.create(block.purse, { kind = "figures_body", colour = LABEL })
    block.cells = { block.level, block.system, block.purse, block.bonus }
    addon.experience_block = block
    block.bar = VGA.Bar.create(block, { kind = "gold" })
    block.divisions = {}
    for index = 1, DIVISIONS - 1 do
        local division = block.bar:CreateTexture(nil, "OVERLAY", nil, 1)
        division:SetColorTexture(0, 0, 0, 0.4)
        block.divisions[index] = division
    end
    block.hatch = create_hatch(block.bar)
    block.second = VGA.Bar.create(block, { kind = "hunter" })
    block.second.hatch = create_hatch(block.second)
    block.second:Hide()
    block.rested = VGA.Fill.create(block.bar, { shine = true })
    block.rested:SetAllPoints()
    block.rested.shine:SetAlpha(RESTED_ALPHA)
    block.rested.shine:Hide()
    addon.create_experience_tips(block)
    block:SetScript("OnSizeChanged", addon.update_experience)
    return block
end

function addon.read_experience_labels()
    return VGA.Settings.read("xp_labels") ~= "off"
end

local function read_memory()
    local now = GetTime()
    if now - memory.read < MEMORY_EVERY then return memory.used end
    memory.read = now
    local update = UpdateAddOnMemoryUsage or (C_AddOns and C_AddOns.UpdateAddOnMemoryUsage)
    local usage = GetAddOnMemoryUsage or (C_AddOns and C_AddOns.GetAddOnMemoryUsage)
    local count = (C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetNumAddOns()) or (GetNumAddOns and GetNumAddOns()) or 0
    if not (update and usage) then return memory.used end
    update()
    local total = 0
    for index = 1, count do total = total + (usage(index) or 0) end
    memory.used = total
    return total
end

local function read_warning_colour(value, yellow, red, rising)
    local share = rising and (value - yellow * 0.5) / (yellow * 0.5) or (yellow * 1.5 - value) / (yellow * 0.5)
    local from, to = WHITE, WARM
    if (rising and value >= yellow) or (not rising and value <= yellow) then
        share = rising and (value - yellow) / (red - yellow) or (yellow - value) / (yellow - red)
        from, to = WARM, ALARM
    end
    share = math.max(0, math.min(1, share))
    local mixed = {}
    for index = 1, 3 do mixed[index] = from[index] + (to[index] - from[index]) * share end
    return mixed
end

local function read_warning(value, yellow, red, rising)
    local mixed = read_warning_colour(value, yellow, red, rising)
    return string.format("|cff%02x%02x%02x", math.floor(mixed[1] * 255 + 0.5), math.floor(mixed[2] * 255 + 0.5), math.floor(mixed[3] * 255 + 0.5))
end

local function read_system()
    local _, _, _, world = GetNetStats()
    return math.floor((GetFramerate() or 0) + 0.5), world or 0, math.floor(read_memory() / 1024 + 0.5)
end

local function read_memory_warning(used)
    if used < MEMORY_YELLOW then return read_warning(0, MEMORY_YELLOW, MEMORY_RED, true) end
    return read_warning(used, MEMORY_YELLOW, MEMORY_RED, true)
end

local function render_system(kept)
    local frames, latency, used = read_system()
    local parts = {
        string.format("%s%d fps|r", read_warning(frames, 30, 24, false), frames),
        string.format("%s%d ms|r", read_warning(latency, 150, 300, true), latency),
        string.format("%s%d MB|r", read_memory_warning(used), used),
    }
    return table.concat(parts, " · ", #parts - (kept or #parts) + 1, #parts)
end

local function read_slots_colour(free)
    if free <= 0 then return ALARM end
    if free < 5 then return ORANGE end
    if free <= 10 then return WARM end
    return LABEL
end

local function update_purse(block)
    block.dot:SetFontObject(VGA.Face.read_frame_font("body"))
    block.purse.grid = block.purse.grid or VGA.Grid.create(block.purse, { columns = { "auto", "auto", "auto" }, gap = PURSE_APART, y = "top", row = 0 })
    VGA.Grid.update(block.purse.grid, { rows = { { block.money, block.dot, block.slots } }, width = false, start = 0 })
    local width = VGA.Grid.read_size(block.purse.grid)
    block.purse:SetSize(width, VGA.Scale.read_size(0) + read_draft(5))
end

local function read_cell_width(cell)
    return cell.GetStringWidth and cell:GetStringWidth() or cell:GetWidth() or 0
end

local function read_cell_x(index, count)
    if index == 1 then return "left" end
    if index == count then return "right" end
    return "middle"
end

function addon.read_status_gaps(block)
    local shown = {}
    for _, cell in ipairs(block.cells) do
        if cell:IsShown() then shown[#shown + 1] = cell end
    end
    local column = ((block:GetWidth() or 0) - 2 * INSET) / math.max(#shown, 1)
    local gaps, last
    gaps = {}
    for index, cell in ipairs(shown) do
        local width, start = read_cell_width(cell), INSET + (index - 1) * column
        local align = read_cell_x(index, #shown)
        local left = align == "left" and start or align == "right" and start + column - width or start + (column - width) / 2
        if last then gaps[#gaps + 1] = left - last end
        last = left + width
    end
    return gaps
end

local function check_status_room(block)
    for _, gap in ipairs(addon.read_status_gaps(block)) do
        if gap < read_draft(STATUS_ROOM) then return false end
    end
    return true
end

local function update_columns(block)
    local shown, columns, aligned = {}, {}, {}
    for _, cell in ipairs(block.cells) do
        if cell:IsShown() then shown[#shown + 1] = cell end
    end
    block.money:SetHeight(VGA.Scale.read_size(0) + read_draft(5))
    for index in ipairs(shown) do columns[index], aligned[index] = "rest", read_cell_x(index, #shown) end
    block.columns_grid = block.columns_grid or VGA.Grid.create(block, { padding = { 0, INSET, 0, INSET }, y = "top", row = 0 })
    VGA.Grid.update(block.columns_grid, { columns = columns, x = aligned, rows = { shown }, width = (block:GetWidth() or 0) or false, start = 0 })
end


function addon.update_experience_status(block)
    local wanted = addon.read_experience_labels() and VGA.Settings.read("xp_system") ~= "off"
    for kept = SYSTEM_PARTS, 0, -1 do
        block.system:SetShown(wanted and kept > 0)
        if kept > 0 then block.system:SetText(render_system(kept)) end
        if not wanted or check_status_room(block) then break end
    end
    update_columns(block)
end

local function update_extras(block)
    if not block then return end
    local shown = addon.read_experience_labels()
    block.system:SetShown(shown and VGA.Settings.read("xp_system") ~= "off")
    block.purse:SetShown(shown and VGA.Settings.read("xp_money") ~= "off")
    VGA.Money.update(block.money, { copper = GetMoney() })
    block.slots:SetFontObject(VGA.Face.read_frame_font("figures_body"))
    local used, total = addon.read_bag_slots()
    block.slots:SetText(string.format("%d/%d", used, total))
    block.slots:SetTextColor(unpack(read_slots_colour(total - used)))
    update_purse(block)
    addon.update_experience_status(block)
end

local function read_shade(chosen, fallback)
    local wanted = chosen or fallback
    for index, shade in ipairs(SHADES) do
        if shade == wanted then return index, shade end
    end
    return read_shade(fallback, fallback)
end

function addon.read_experience_shade()
    return read_shade(VGA.Settings.read("xp_colour"), "mage")
end

function addon.read_reputation_shade()
    return read_shade(VGA.Settings.read("reputation_colour"), "hunter")
end

local function create_shade_row(page, title, shades, chosen, key)
    local swatches = {}
    for index, shade in ipairs(shades) do swatches[index] = { colour = SWATCHES[shade] } end
    local function write_shade(_, index)
        VGA.Settings.write(key, shades[index])
    end
    return VGA.Row.create(page, { label = title, control = VGA.PictureChoice, plan = { items = swatches, chosen = chosen, on_choose = write_shade, kind = "swatch" } })
end

local function check_loose()
    return VGA.Settings.read("mainbar_form") == "loose"
end

local function write_both(_, on)
    VGA.Settings.write("xp_both", on and "both" or "one")
end

local function create_experience_page(page)
    local texts = VGA.TEXTS
    local function write_xp_labels(_, on)
        VGA.Settings.write("xp_labels", on and "on" or "off")
    end
    local function write_system_values(_, on)
        VGA.Settings.write("xp_system", on and "on" or "off")
    end
    local function write_money(_, on)
        VGA.Settings.write("xp_money", on and "on" or "off")
    end
    local function write_xp_time(_, index)
        VGA.Settings.write("xp_pace", index == 2 and "fight" or "minute")
    end
    page.rows = {
        VGA.Row.create(page, { label = texts.xp_labels, control = VGA.Switch, plan = { on = addon.read_experience_labels(), on_change = write_xp_labels } }),
        VGA.Row.create(page, { label = texts.system_values, control = VGA.Switch, plan = { on = VGA.Settings.read("xp_system") ~= "off", on_change = write_system_values } }),
        VGA.Row.create(page, { label = texts.money, control = VGA.Switch, plan = { on = VGA.Settings.read("xp_money") ~= "off", on_change = write_money } }),
        create_shade_row(page, texts.xp_colour, SHADES, addon.read_experience_shade(), "xp_colour"),
        create_shade_row(page, texts.reputation_colour, SHADES, addon.read_reputation_shade(), "reputation_colour"),
        VGA.Row.create(page, { label = texts.xp_and_reputation, control = VGA.Switch, plan = { on = VGA.Settings.read("xp_both") == "both", on_change = write_both } }),
        VGA.Row.create(page, { label = texts.xp_time, control = VGA.Choice, plan = { labels = { texts.every_minute, texts.after_fight }, chosen = VGA.Settings.read("xp_pace") == "fight" and 2 or 1, on_choose = write_xp_time } }),
    }
    for _, row in ipairs(VGA.WidgetRows.create(page, { page_key = "experience", entries = {
        { key = "xpbar", title = texts.xp_bar, sized = true, when = check_loose },
    } })) do page.rows[#page.rows + 1] = row end
end

VGA.Module.create({ key = "experience", title = VGA.TEXTS.experience, icon = "TabExperience", tab = create_experience_page })

function addon.read_experience_height()
    return (addon.read_experience_labels() and VGA.Scale.read_size(0) + read_draft(5) or 0) + read_draft(14)
end

local function update_marks(block, height)
    local width = block.bar:GetWidth()
    for index, division in ipairs(block.divisions) do
        division:ClearAllPoints()
        division:SetPoint("TOPLEFT", block.bar, "TOPLEFT", math.floor(width * index / DIVISIONS + 0.5), 0)
        division:SetSize(1, height)
    end
end

local function read_mixed(colour, other, share)
    return { colour[1] + (other[1] - colour[1]) * share, colour[2] + (other[2] - colour[2]) * share, colour[3] + (other[3] - colour[3]) * share }
end

local function update_fill(block, shade, spent)
    local top, bottom = VGA.Bar.read_colours(shade)
    local share = spent and SPENT_SHARE or 0
    VGA.Fill.update(block.bar, { top = read_mixed(top, SPENT_GREY, share), bottom = (read_mixed(bottom, SPENT_GREY, share)) or false, alpha = 1 })
    VGA.Fill.update(block.rested, { top = top, bottom = false, alpha = RESTED_ALPHA })
end

local function read_reputation()
    local watched = C_Reputation and C_Reputation.GetWatchedFactionData and C_Reputation.GetWatchedFactionData()
    if watched and watched.name then
        local low, high = watched.currentReactionThreshold or 0, watched.nextReactionThreshold or 0
        return { name = watched.name, reaction = watched.reaction, have = (watched.currentStanding or 0) - low, most = math.max(high - low, 0), standing = watched.currentStanding or 0, top = high }
    end
    if GetWatchedFactionInfo then
        local name, reaction, low, high, value = GetWatchedFactionInfo()
        if name then return { name = name, reaction = reaction, have = value - low, most = math.max(high - low, 0), standing = value, top = high } end
    end
    return nil
end

addon.read_watched_reputation = read_reputation

local function read_standing_name(reaction)
    return _G["FACTION_STANDING_LABEL" .. tostring(reaction)] or ""
end

local function update_reputation_texts(block, faction)
    local share = faction.most > 0 and math.min(faction.have / faction.most, 1) or 1
    block.level:SetText(string.format("%s %s · %d %%", VGA.TEXTS.reputation_short, read_standing_name(faction.reaction), math.floor(share * 100)))
    block.bonus:SetText(faction.name)
    block.bonus:SetTextColor(unpack(LABEL))
end

local function update_progress(block, faction, most, bonus)
    local _, shade = (faction and addon.read_reputation_shade or addon.read_experience_shade)()
    VGA.Bar.update(block.bar, { kind = shade })
    block.mode = faction and "reputation" or "experience"
    block.hatch:SetShown(faction ~= nil)
    if faction then
        update_fill(block, shade, false)
        block.rested:Hide()
        VGA.Bar.update_value(block.bar, faction.most > 0 and faction.have or 1, faction.most > 0 and faction.most or 1)
        return
    end
    update_fill(block, shade, bonus <= 0)
    local have = UnitXP("player") or 0
    block.rested:SetShown(bonus > 0)
    block.rested:SetMinMaxValues(0, most)
    local rested = math.min(have + bonus * most, most)
    block.rested:SetValue(rested)
    if bonus > 0 and block.rested_was and rested > block.rested_was then VGA.Bar.render_shine(block.rested) end
    block.rested_was = bonus > 0 and rested or nil
    block.rested:SetFrameLevel(math.max(0, block.bar:GetFrameLevel() - 1))
    VGA.Bar.update_value(block.bar, have, most)
end

local function update_second(block, faction, height)
    local second = block.second
    second:SetShown(faction ~= nil)
    if not faction then return end
    local _, shade = addon.read_reputation_shade()
    second:ClearAllPoints()
    second:SetPoint("BOTTOMLEFT")
    second:SetPoint("BOTTOMRIGHT")
    second:SetHeight(height)
    VGA.Bar.update(second, { radius = math.min(read_draft(4), math.floor(height / 2)) })
    VGA.Bar.update(second, { kind = shade })
    second.hatch:Show()
    VGA.Bar.update_value(second, faction.most > 0 and faction.have or 1, faction.most > 0 and faction.most or 1)
end



function addon.update_experience(block)
    local most = UnitXPMax("player") or 0
    block:SetShown(most > 0)
    if most <= 0 then return end
    local height = read_draft(14)
    local share = math.min((UnitXP("player") or 0) / most, 1)
    local bonus = (GetXPExhaustion() or 0) / most
    block.level:SetFontObject(VGA.Face.read_frame_font("figures_body"))
    block.bonus:SetFontObject(VGA.Face.read_frame_font("figures_body"))
    local watched = read_reputation()
    local both = watched ~= nil and VGA.Settings.read("xp_both") == "both"
    local faction = not both and watched or nil
    block.level:SetShown(addon.read_experience_labels())
    block.bonus:SetShown(addon.read_experience_labels())
    block.system:SetFontObject(VGA.Face.read_frame_font("figures_body"))
    update_extras(block)
    if faction then
        update_reputation_texts(block, faction)
    else
        local estimate = block.estimate and string.format(" (%s)", block.estimate) or ""
        block.level:SetText(string.format("%s %d · %d %%%s", VGA.TEXTS.level_short, UnitLevel("player") or 0, math.floor(share * 100), estimate))
        block.bonus:SetText(bonus > 0 and string.format("%s +%d %%", VGA.TEXTS.rested, math.floor(bonus * 100 + 0.5)) or VGA.TEXTS.no_bonus)
        block.bonus:SetTextColor(unpack(bonus > 0 and LABEL or VGA.COLOURS.quiet))
    end
    update_columns(block)
    local half = both and math.floor((height - BOTH_GAP) / 2) or height
    block.bar:ClearAllPoints()
    block.bar:SetPoint("BOTTOMLEFT", 0, both and half + BOTH_GAP or 0)
    block.bar:SetPoint("BOTTOMRIGHT", 0, both and half + BOTH_GAP or 0)
    block.bar:SetHeight(half)
    VGA.Bar.update(block.bar, { radius = math.min(read_draft(4), math.floor(half / 2)) })
    update_progress(block, faction, most, bonus)
    update_marks(block, half)
    update_second(block, both and watched or nil, half)
end

local function render_left(seconds)
    local texts = VGA.TEXTS
    local hours, minutes = math.floor(seconds / 3600), math.ceil((seconds % 3600) / MINUTE)
    if hours > 0 then return string.format("~%d %s %d %s", hours, texts.hours, minutes, texts.minutes) end
    return string.format("~%d %s", math.max(minutes, 1), texts.minutes)
end

local function read_window_total(list, now)
    local total = 0
    for index = #list, 1, -1 do
        if now - list[index][1] > WINDOW then table.remove(list, index) else total = total + list[index][2] end
    end
    return total
end

local function update_estimate()
    local block = addon.experience_block
    if not block then return end
    local now = GetTime()
    if read_reputation() then return end
    local total = read_window_total(gains, now)
    local elapsed = math.min(WINDOW, now - (seen.since or now))
    local most, have = UnitXPMax("player") or 0, UnitXP("player") or 0
    block.estimate = most > 0 and elapsed > 0 and total > 0 and render_left((most - have) / (total / elapsed)) or nil
    addon.update_experience(block)
end

local function write_gain()
    local have, most = UnitXP("player") or 0, UnitXPMax("player") or 0
    if seen.have then
        local gained = have >= seen.have and have - seen.have or (seen.most - seen.have) + have
        if gained > 0 then gains[#gains + 1] = { GetTime(), gained } end
    end
    seen.have, seen.most = have, most
end

local function update_faction()
    if addon.experience_block then addon.update_experience(addon.experience_block) end
    update_estimate()
end

local events = CreateFrame("Frame")
for _, name in ipairs({ "PLAYER_LOGIN", "PLAYER_XP_UPDATE", "PLAYER_REGEN_ENABLED", "PLAYER_MONEY", "UPDATE_FACTION" }) do events:RegisterEvent(name) end
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        seen.since = GetTime()
        write_gain()
        C_Timer.After(1, function() VGA.Safely.update("experience estimate", update_estimate) end)
        C_Timer.NewTicker(1, function() VGA.Safely.update("experience values", update_extras, addon.experience_block) end)
        C_Timer.NewTicker(MINUTE, function()
            if VGA.Settings.read("xp_pace") ~= "fight" then VGA.Safely.update("experience estimate", update_estimate) end
        end)
    elseif event == "PLAYER_XP_UPDATE" then
        write_gain()
    elseif event == "UPDATE_FACTION" then
        VGA.Safely.update("experience reputation", update_faction)
    elseif event == "PLAYER_MONEY" then
        VGA.Safely.update("experience money", update_extras, addon.experience_block)
    elseif VGA.Settings.read("xp_pace") == "fight" then
        VGA.Safely.update("experience estimate", update_estimate)
    end
end)

addon.read_system, addon.read_warning_colour = read_system, read_warning_colour
addon.read_memory_warning = read_memory_warning
