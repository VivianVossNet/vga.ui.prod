-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's trade window between two players, as the accepted draft draws it (manual/view/vga-trade.html A, the owner on 14 December 2026 choosing A, K1389), in the look of the UX adviser's counter-draft the owner took the same day (manual/view/vga-trade-ux.html »Vorschlag«, K1391) - each side a card on one left edge, empty places dashed, the hint once, the place apart carrying its own words, 520 draft pixels wide: LibVGA's window »Handel mit …« with its pin and close, two of LibVGA's item columns beside one another - »Du gibst« at the left, »… gibt« at the right -, each its gold line first, then six item rows and »Wird nicht gehandelt« apart; the side that accepted ringed in green with the chip »Angenommen«; the foot »Abbrechen« and »Handeln«, its note the hint how to place an item, »Warte auf …« once we accepted, and in red »… hat das Angebot geändert« when the game warns of it. Gold is given only through the game's own field, which the game forbids every addon to set (K1388): the game's trade window stays shown beneath ours, cleared but for that field and out of the mouse's reach (VGA.GameVeil kept), at the scale of ours and above it, laid by the grid so its field stands in the room our left column keeps for it - measured on the owner's PC on 14 December 2026: the field so laid takes the gold typed, an item clicked in and »Handeln« reach the game unblocked. Our rows do what the game's slots do: a click places the item on the cursor or takes it back, a modified click links it, the other's row apart takes an enchantment; an item enchanted in a row apart carries the enchantment's name beneath its own in green, as the game writes it, and shimmers as the bags' new items do (K1393) - the player's item reads its enchantment fifth, the other's sixth, as the game hands them. The bags open with the trade. Closing ours, or »Abbrechen« before we accepted, ends the trade; after we accepted »Abbrechen« takes the acceptance back, as the game's own button does.

-- {K1393} {K1391} {K1389} {K1388}

local VGA = LibVGA
local colours = VGA.COLOURS
local WIDTH = 520
local SIDE = 14
local GAP = 10
local TOP = 6
local SLOTS = 6
local APART = 7
local FIELD = { 150, 20 }
local FIELD_LEFT, FIELD_TOP = 11, 61
local GAME_STRATA = "MEDIUM"
local OVER_STRATA = "FULLSCREEN"
local window
local state = { ours = 0, theirs = 0 }

local function read_partner()
    return GetUnitName and GetUnitName("NPC") or ""
end

local function read_ours(index)
    local name, icon, count, quality, enchantment = GetTradePlayerItemInfo(index)
    return name, icon, count, quality, nil, enchantment
end

local function update_enchanted(item, enchantment)
    item.sub, item.sub_colour, item.shimmer = enchantment, colours.green, true
end

local function read_item(read_slot, read_item_link, index)
    local name, icon, count, quality, usable, enchantment = read_slot(index)
    if not name then return nil end
    local link = read_item_link and read_item_link(index)
    local item = { icon = icon, name = name, quality = quality, count = count or 0, id = link and C_Item.GetItemInfoInstant(link), unusable = usable == false }
    if index == APART and enchantment then update_enchanted(item, enchantment) end
    return item
end

local function read_side_items(read_slot, read_link)
    local items = {}
    for index = 1, APART do items[index] = read_item(read_slot, read_link, index) end
    return items
end

local function read_link(column, index)
    if column == window.ours then return GetTradePlayerItemLink(index) end
    return GetTradeTargetItemLink(index)
end

local function render_slot_clicked(column, index)
    if IsModifiedClick() and HandleModifiedItemClick(read_link(column, index)) then return end
    if column == window.ours then return ClickTradeButton(index) end
    if index == APART then ClickTargetTradeButton(index) end
end

local function update_slot_tip(column, index, tip)
    if column == window.ours then tip:SetTradePlayerItem(index) else tip:SetTradeTargetItem(index) end
    return true
end

local function read_note()
    local texts, partner = VGA.TEXTS, read_partner()
    if C_TradeInfo and C_TradeInfo.ShouldShowTradeOfferWarning and C_TradeInfo.ShouldShowTradeOfferWarning() then return string.format(texts.trade_changed, partner), colours.red end
    if state.ours == 1 then return string.format(texts.trade_waiting, partner), false end
    return texts.trade_hint, false
end

local function read_badge(accepted)
    return accepted == 1 and { kind = "green", word = VGA.TEXTS.trade_accepted } or false
end

local function update_game_field()
    TradeFrame:SetScale(window:GetEffectiveScale() / UIParent:GetEffectiveScale())
    TradeFrame:SetFrameStrata(OVER_STRATA)
    VGA.Grid.update(window.field_grid, { rows = { { TradeFrame } }, padding = { { pixels = -FIELD_TOP }, 0, 0, { pixels = -FIELD_LEFT } }, width = false })
end

local function update_trade()
    local texts, partner = VGA.TEXTS, read_partner()
    local body = VGA.Window.read_body_width(VGA.Scale.read_draft_size(WIDTH))
    local width = (body - 2 * VGA.Scale.read_draft_size(SIDE) - VGA.Scale.read_draft_size(GAP)) / 2
    VGA.ItemColumn.update(window.ours, { heading = texts.trade_ours, kept_word = texts.trade_kept, money_word = texts.trade_gold, empty_word = texts.trade_put, badge = read_badge(state.ours), items = read_side_items(read_ours, GetTradePlayerItemLink), accepted = state.ours == 1, width = width })
    VGA.ItemColumn.update(window.theirs, { heading = string.format(texts.trade_theirs, partner), kept_word = texts.trade_kept, money_word = texts.trade_gold, empty_word = "", badge = read_badge(state.theirs), copper = GetTargetTradeMoney() or 0, items = read_side_items(GetTradeTargetItemInfo, GetTradeTargetItemLink), accepted = state.theirs == 1, width = width })
    VGA.Grid.update(window.sides, { rows = { { window.ours, window.theirs } }, width = body, start = 0 })
    local note, ink = read_note()
    VGA.Window.update(window, { title = string.format(texts.trade_with, partner), note = note, note_colour = ink })
    VGA.Button.update(window.foot.buttons[2], { enabled = state.ours ~= 1 })
    window:SetSize(VGA.Scale.read_draft_size(WIDTH), VGA.Window.read_frame_height(window) + select(2, VGA.Grid.read_size(window.sides)))
    VGA.Window.update(window)
    update_game_field()
end

local function render_cancelled()
    if state.ours == 1 then return CancelTradeAccept() end
    window:Hide()
end

local function render_accepted()
    AcceptTrade()
end

local function render_window_closed()
    if TradeFrame and TradeFrame:IsShown() then HideUIPanel(TradeFrame) end
end

local function create_window()
    local texts = VGA.TEXTS
    window = VGA.Window.create({ name = "VGATradeWindow", title = "", note = "", buttons = {
        { words = texts.cancel, kind = "plain", on_click = render_cancelled },
        { words = texts.trade_do, kind = "gold", on_click = render_accepted },
    } })
    window.ours = VGA.ItemColumn.create(window.body, { rows = SLOTS, kept = true, room = FIELD, on_click = render_slot_clicked, tip = update_slot_tip })
    window.theirs = VGA.ItemColumn.create(window.body, { rows = SLOTS, kept = true, on_click = render_slot_clicked, tip = update_slot_tip })
    window.sides = VGA.Grid.create(window.body, { columns = { "rest", "rest" }, gap = GAP, padding = { TOP, SIDE, 0, SIDE }, row = 0, y = "top" })
    window.field_grid = VGA.Grid.create(window.ours.room, { columns = { "auto" }, row = 0, x = "left", y = "top" })
    VGA.Window.update(window, { on_close = render_window_closed })
end

local function update_opened()
    if not window then create_window() end
    state.ours, state.theirs = 0, 0
    VGA.GameVeil.update(TradeFrame, { kept = TradePlayerInputMoneyFrame, veiled = true })
    VGA.Window.update(window, { placed = true })
    window:Show()
    update_trade()
    if OpenAllBags then OpenAllBags() end
end

local function update_shown()
    if window and window:IsShown() then update_trade() end
end

local function update_accept_state(ours, theirs)
    state.ours, state.theirs = ours or 0, theirs or 0
    update_shown()
end

local function update_closed()
    if not window then return end
    state.ours, state.theirs = 0, 0
    VGA.GameVeil.update(TradeFrame, { kept = false, veiled = false })
    TradeFrame:SetFrameStrata(GAME_STRATA)
    if window:IsShown() then window:Hide() end
end

local function update_relaid()
    if window and window:IsShown() then update_game_field() end
end

local function update_relaid_safely()
    VGA.Safely.update("trade relaid", update_relaid)
end

local function create_hooks()
    if UpdateUIPanelPositions then hooksecurefunc("UpdateUIPanelPositions", update_relaid_safely) end
end

local HEARD = { PLAYER_LOGIN = create_hooks, TRADE_SHOW = update_opened, TRADE_UPDATE = update_shown, TRADE_PLAYER_ITEM_CHANGED = update_shown, TRADE_TARGET_ITEM_CHANGED = update_shown, TRADE_MONEY_CHANGED = update_shown, PLAYER_TRADE_MONEY = update_shown, TRADE_UPDATE_WARNINGS = update_shown, GET_ITEM_INFO_RECEIVED = update_shown, TRADE_ACCEPT_UPDATE = update_accept_state, TRADE_CLOSED = update_closed }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "PLAYER_LOGIN", "TRADE_SHOW", "TRADE_UPDATE", "TRADE_PLAYER_ITEM_CHANGED", "TRADE_TARGET_ITEM_CHANGED", "TRADE_MONEY_CHANGED", "PLAYER_TRADE_MONEY", "TRADE_UPDATE_WARNINGS", "GET_ITEM_INFO_RECEIVED", "TRADE_ACCEPT_UPDATE", "TRADE_CLOSED" })
events:SetScript("OnEvent", function(_, event, first, second) VGA.Safely.update("trade " .. event, HEARD[event], first, second) end)
