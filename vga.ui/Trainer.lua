-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's trainer, as the accepted draft draws it (manual/view/vga-npc-windows.html, K0830, K0831): LibVGA's list dialog (VGA.ListWindow.create, K0871) headed with the trainer's name, each service's tooltip, as the game gives it, over its picture and name (K0911), the picture of a service to be learnt only later veiled red as everywhere (K0933), a profession's recipe - its level 0, its skill named by the game - with no second line and, while later, a red chip with the rank it needs, »ab 75«, which GetTrainerServiceSkillReq gives as its second answer (K0939), the player's own rank in the skill, »Kochkunst 12/75«, as a green badge at the foot's left, the chosen skill in the grey note after it (K0938), since Forever gives no rank a recipe needs (K0935, K0936, K0937), a choice of what is shown - Lernbar, Später, Gelernt, what can be learnt now by default -, every skill as LibVGA's item row with its picture, a recipe's name in the quality of the item it makes - read from the made item the game's tooltip data of the service names (C_TooltipInfo.GetTrainerService, C_Item.GetItemQualityByID), loaded where the game does not know it yet (K1025) -, its rank beneath and its cost in our coins; a click chooses a skill; the foot carries »Alles lernen«, which learns every skill that can be learnt now and is paid for, as the adviser proposed and the owner took, and the gold »Lernen« for the chosen one, the chosen skill in the note; above the group the search and the choice, the heads Fähigkeit, Lernbar - »Zustand« until the owner found it unfitting (K0940) -, Kosten, each skill in its cell with rank and level beneath and its state as a chip, the player's gold in the status line (K0836). The game's trainer window is veiled, never hidden, so the visit stays open (K0835). The game's GetTrainerServiceInfo is read in either order - name, rank, kind as the old client answers, or name, kind, picture, level as the new -, its raw answer for the first skill kept once in the store measures.trainer_service_info; the search and the choice are the list dialog's tools, LibVGA's search bar (VGA.SearchBar.create, K0873) fed here, side by side, the search taking the room the choice leaves (K0849). A skill the player cannot pay for yet shows its cost in red, its chip still »Lernbar«, and »Lernen« is off while it is chosen; »Alles lernen« learns what the gold pays for (K0994). At each look at a trainer the lowest level of a skill still beyond the character is kept (the settings' store trainer, the character's state, K1195), so vga.ui/Risetoast.lua can tell »Neue Fähigkeiten beim Lehrer« when that level is reached (K1040).

-- {K1198} {K1195} {K1163} {K1159} {K1154} {K1146} {K1136} {K1040} {K1025} {K0994} {K0940} {K0939} {K0938} {K0937} {K0936} {K0933} {K0911} {K0909} {K0873} {K0860} {K0871} {K0849} {K0839} {K0838} {K0836} {K0835} {K0830} {K0831} {K0832}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
VGA.Settings.create({ key = "trainer", state = true })
local WIDTH, HEIGHT = 480, 470
local STATES = { available = "green", unavailable = "grey", used = "gold" }
local KINDS = { "available", "unavailable", "used" }
local SERVICE_KINDS = { available = true, unavailable = true, used = true, header = true }
local window, tools

local function read_service(index)
    local name, second, third, fourth = GetTrainerServiceInfo(index)
    if SERVICE_KINDS[second] then return name, "", second, third, fourth end
    return name, second or "", third
end

local function write_service_measure()
    if not (GetNumTrainerServices and (GetNumTrainerServices() or 0) > 0) then return end
    local answers = { GetTrainerServiceInfo(1) }
    local kinds = {}
    for index = 1, 4 do kinds[index] = type(answers[index]) .. ":" .. tostring(answers[index]) end
    VGA.Settings.write_store("measures", "trainer_service_info", table.concat(kinds, " | "))
end

local function read_skill_rank(name)
    local found = GetProfessions and { GetProfessions() } or {}
    for slot = 1, 6 do
        local rank_name, rank, most
        if found[slot] then rank_name, _, rank, most = GetProfessionInfo(found[slot]) end
        if rank_name == name then return rank, most end
    end
    for index = 1, (GetNumSkillLines and GetNumSkillLines() or 0) do
        local line_name, header, _, rank, _, _, most = GetSkillLineInfo(index)
        if line_name == name and not header then return rank, most end
    end
end

local function read_made_quality(index)
    if not (C_TooltipInfo and C_TooltipInfo.GetTrainerService and C_Item and C_Item.GetItemQualityByID) then return 1 end
    local data = C_TooltipInfo.GetTrainerService(index)
    local item = Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item
    if not (data and data.id and data.type == item) then return 1 end
    local quality = C_Item.GetItemQualityByID(data.id)
    if quality == nil and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(data.id) end
    return quality or 1
end

local function read_skill(index)
    if not GetTrainerServiceSkillReq then return nil end
    local name, needed = GetTrainerServiceSkillReq(index)
    if type(name) ~= "string" or name == "" then return nil end
    return name, needed
end

local function read_services()
    local services, wanted = {}, KINDS[tools.choice.chosen or 1]
    local search = (tools.input:GetText() or ""):lower()
    for index = 1, (GetNumTrainerServices and GetNumTrainerServices() or 0) do
        local name, rank, kind, picture, needed_level = read_service(index)
        if name and kind == wanted and (search == "" or name:lower():find(search, 1, true)) then
            local icon = picture or (GetTrainerServiceIcon and GetTrainerServiceIcon(index))
            local skill, needed
            local level = needed_level or (GetTrainerServiceLevelReq and GetTrainerServiceLevelReq(index)) or 0
            if level == 0 then skill, needed = read_skill(index) end
            services[#services + 1] = { index = index, name = name, rank = rank or "", level = level, kind = kind, icon = icon, cost = GetTrainerServiceCost and GetTrainerServiceCost(index) or 0, skill = skill, needed = needed, quality = read_made_quality(index) }
        end
    end
    return services
end

local function render_chosen(row)
    window.chosen_index = row.item and row.item.index
    window.chosen_name = row.item and (row.item.rank ~= "" and row.item.name .. " · " .. row.item.rank or row.item.name)
    addon.update_trainer()
end

local function update_service_tip(row, tip)
    if not (row.item and tip.SetTrainerService) then return false end
    tip:SetTrainerService(row.item.index)
    return true
end

local function create_row(parent)
    local row = VGA.ItemRow.create(parent, { choosable = true, cell = true, on_click = render_chosen, tip = update_service_tip })
    row.state = VGA.Chip.create(row)
    row.money = VGA.Money.create(row, { colour = colours.ink, kind = "small" })
    return row
end

local function read_sub(item, texts)
    if item.skill then return nil end
    if item.rank ~= "" then return string.format(texts.rank_level, item.rank, item.level) end
    return string.format(texts.from_level, item.level)
end

local function read_later_word(item, texts)
    if item.needed then return string.format(texts.trainer_needs, item.needed) end
    if item.skill then return texts.trainer_higher end
    return string.format(texts.from_level, item.level)
end

local function check_short(item)
    return item ~= nil and item.kind == "available" and item.cost > (GetMoney and GetMoney() or 0)
end

local function read_chosen_item()
    for _, item in ipairs(window.items or {}) do
        if item.index == window.chosen_index then return item end
    end
    return nil
end

local function update_row(row, item)
    local sheet = window.listing.table
    local columns = sheet.columns
    row.item = item
    local texts = VGA.TEXTS
    local sub = read_sub(item, texts)
    VGA.ItemRow.update(row, { item = { icon = item.icon, name = item.name, quality = item.quality, sub = sub, unusable = item.kind == "unavailable" }, left = sheet.pad, right = sheet.pad + columns.rights[1] })
    VGA.ItemRow.update(row, { chosen = (window.chosen_index == item.index) or false })
    local words = { available = texts.learnable, unavailable = read_later_word(item, texts), used = texts.learnt }
    local later_red = item.kind == "unavailable" and item.needed ~= nil
    VGA.Chip.update(row.state, { kind = (later_red and "red" or STATES[item.kind] or "grey") or "grey", arrow = false, figure = (words[item.kind] or "") or "" })
    VGA.Money.update(row.money, { copper = item.cost or 0 })
    VGA.Money.update(row.money, { colour = check_short(item) and VGA.Chip.read_colour("red") or false })
    VGA.Grid.update_columns(row, columns, sheet.pad, { { row.state, 2, "right" }, { row.money, 3, "right" } })
end

local function render_learnt()
    if window.chosen_index and BuyTrainerService then BuyTrainerService(window.chosen_index) end
end

local function render_all_learnt()
    local purse = GetMoney and GetMoney() or 0
    for _, item in ipairs(window.items or {}) do
        if item.cost <= purse and BuyTrainerService then
            BuyTrainerService(item.index)
            purse = purse - item.cost
        end
    end
end

local function read_own_skill()
    for index = 1, (GetNumTrainerServices and GetNumTrainerServices() or 0) do
        local skill = read_skill(index)
        if skill then
            local rank, most = read_skill_rank(skill)
            return rank and string.format(VGA.TEXTS.trainer_skill, skill, rank, most or rank) or skill
        end
    end
end

local function write_trainer_next()
    local own, next_level = UnitLevel("player") or 0, nil
    for index = 1, (GetNumTrainerServices and GetNumTrainerServices() or 0) do
        local level = GetTrainerServiceLevelReq and GetTrainerServiceLevelReq(index) or 0
        if level > own and (not next_level or level < next_level) then next_level = level end
    end
    VGA.Settings.delete_store("trainer_next")
    VGA.Settings.write_store("trainer", "next", next_level)
end

function addon.update_trainer()
    if not (window and window:IsShown()) then return end
    write_trainer_next()
    window.items = read_services()
    local skill = read_own_skill()
    VGA.ListWindow.update(window, { items = window.items, note = window.chosen_name or "", badge = skill and { kind = "green", word = skill } or false })
    local chosen = read_chosen_item()
    VGA.Button.update(window.foot.buttons[2], { enabled = (chosen ~= nil and not check_short(chosen)) or false })
end

local function render_kind()
    window.chosen_index = nil
    addon.update_trainer()
end

local function render_closed()
    VGA.GameVeil.update_ended(ClassTrainerFrame, { close = CloseTrainer })
end

local function render_window_closed()
    VGA.Safely.update("trainer closed", render_closed)
end

local STATE_ORDER = { available = 1, unavailable = 2, used = 3 }

local function read_name_sort(item)
    return (item.name or ""):lower()
end

local function read_state_sort(item)
    return (STATE_ORDER[item.kind] or 4) * 1000 + (item.level or 0)
end

local function read_cost_sort(item)
    return item.cost or 0
end

local function create_tools(parent, listing)
    local texts = VGA.TEXTS
    tools = VGA.SearchBar.create(parent, { hint = texts.skills_search, labels = { texts.learnable, texts.later, texts.learnt }, on_search = addon.update_trainer, on_choose = render_kind, gap = listing.tools_grid.plan.gap })
    return tools
end

local function update_tools(_, width)
    VGA.SearchBar.update(tools, { width = width })
    return { tools }
end

local function create_window()
    local texts = VGA.TEXTS
    local columns = { { key = "head_skill", word = texts.head_skill, sort = read_name_sort }, { key = "head_state", word = texts.head_state, least = 90, x = "right", sort = read_state_sort }, { key = "head_cost", word = texts.head_cost, least = "money", x = "right", sort = read_cost_sort } }
    local buttons = { { words = texts.learn_all, kind = "plain", on_click = render_all_learnt }, { words = texts.learn, kind = "gold", on_click = render_learnt } }
    window = VGA.ListWindow.create({ name = "VGATrainerWindow", title = texts.trainer, buttons = buttons, width = WIDTH, height = HEIGHT, table = { columns = columns, create_row = create_row, update_row = update_row }, tools = { create = create_tools, update = update_tools } })
    VGA.Window.update(window, { on_close = render_window_closed })
end

local function update_opened()
    if not window then create_window() end
    VGA.GameVeil.update(ClassTrainerFrame, { veiled = true })
    VGA.Window.update(window, { title = VGA.Figure.read_title(VGA.TEXTS.trainer) })
    VGA.Choice.update(tools.choice, { chosen = 1 })
    window.chosen_index = nil
    VGA.Window.update(window, { placed = true })
    window:Show()
    VGA.Safely.update("trainer measure", write_service_measure)
    addon.update_trainer()
end

local function update_closed()
    if window and window:IsShown() then window:Hide() end
end

local HEARD = { TRAINER_SHOW = update_opened, TRAINER_CLOSED = update_closed, TRAINER_UPDATE = addon.update_trainer, PLAYER_MONEY = addon.update_trainer, GET_ITEM_INFO_RECEIVED = addon.update_trainer }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "TRAINER_SHOW", "TRAINER_CLOSED", "TRAINER_UPDATE", "PLAYER_MONEY", "GET_ITEM_INFO_RECEIVED" })
events:SetScript("OnEvent", function(_, event) VGA.Safely.update("trainer " .. event, HEARD[event]) end)
