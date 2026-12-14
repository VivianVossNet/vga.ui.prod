-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: vga.ui's quests, written into the talk with the figure (vga.ui/Talk.lua, K0840), for the three moments of a quest - taking it, its progress and handing it in (K0834): the quest's words in the figure's bubbles; the quest's card on a group beneath the talk's line, where the answers stand, as wide as they, headed »Neue Quest«, »Questfortschritt« or »Questabgabe« (K0859) - its title with the quest's vaulted sign as the talk's answers carry it, the gold »!« and after the title the green chip »Verfügbar« for a quest offered, the gold chip »Abgeben« after the title of one that can be handed in (K0880), the gold »?« for one to hand in, the silver »?« for one still under way (K0854), its objectives and its rewards each under LibVGA's section, its small heading in capitals (VGA.Section.create, K0873), the rewards as item rows with their picture, quality, kind or count, their tooltip only over picture and name (K0786), where there is a choice each choice an item row, the chosen one marked only by LibVGA's active row (K0830) - chosen only when the quest is handed in; offered, the rewards are only shown, headed »Angebotene Belohnungen« where one is to be chosen (K0913), taking no click, their tooltips kept, each veiled red where the player cannot use it (K0911) -, the experience as a gold chip flush right, the money left of it with a gap (K0836, K0855) -; a quest handed in without items shows no card, only its money and experience, bare, flush right beneath the line (K0843, K0855, K0859); the foot carries Ablehnen and the gold Annehmen, Schließen and Weiter (only once it can be handed in), Zurück and Abschließen, Abschließen off until a reward is chosen where the game offers a choice (K0876); the gold answer stands in the course as the player's bubble before the game answers it. With quests without dialogue on, each moment asks vga.ui/Questauto.lua first and is drawn only where a choice is the player's (K0981). An elite quest's title carries LibVGA's gold chevron right after it, a dungeon's the chevron in the portal's blue glow, as in the tracker (addon.read_marked_title, K1094, K1095). The card of a quest that can be done again carries the sky-blue »!« and »?« (manual/view/vga-quest-blue.html A, K1385).

-- {K1385} {K1146} {K1136} {K1095} {K1094} {K0981} {K0913} {K0911} {K0880} {K0876} {K0873} {K0860} {K0859} {K0857} {K0855} {K0854} {K0843} {K0840} {K0836} {K0834} {K0830} {K0786}

local _, addon = ...
local VGA = LibVGA
local colours = VGA.COLOURS
local ROW = 40
local TITLE_ROW = 34
local PAD = 10
local GAP = 6
local card

local function read_reward(kind, index)
    local name, icon, count, quality = GetQuestItemInfo(kind, index)
    local link = GetQuestItemLink and GetQuestItemLink(kind, index)
    local sort = link and select(7, C_Item.GetItemInfo(link))
    local line = (count or 1) > 1 and string.format(VGA.TEXTS.pieces, count) or (type(sort) == "string" and sort or nil)
    return { kind = kind, index = index, name = name or "", icon = icon, count = count, quality = quality, sub = line, link = link }
end

local function read_rewards(kind, count)
    local rewards = {}
    for index = 1, count do rewards[index] = read_reward(kind, index) end
    return rewards
end

local function update_choice_marks()
    for index, row in ipairs(card.choices) do VGA.ActiveMark.update(row.mark, { on = (row:IsShown() and index == card.chosen) or false }) end
end

local function render_choice(row)
    if not row.reward or row.reward.kind ~= "choice" or card.mode ~= "complete" then return end
    card.chosen = row.reward.index
    update_choice_marks()
    local talk = addon.read_talk_window()
    if talk.foot_plan then talk.foot_plan.ready = true end
    addon.update_talk()
end

local function update_reward_tip(row, tip)
    local reward = row.reward
    if not reward then return false end
    tip:SetQuestItem(reward.kind, reward.index)
    if tip:NumLines() == 0 and reward.link then tip:SetHyperlink(reward.link) end
    return tip:NumLines() > 0
end

local function read_pool_row(pool, index)
    pool[index] = pool[index] or VGA.ItemRow.create(card.rewards, { choosable = true, cell = true, on_click = render_choice, tip = update_reward_tip })
    if not pool[index].mark then pool[index].mark = VGA.ActiveMark.create(pool[index], { label = pool[index].name }) end
    return pool[index]
end

local function write_rewards(rows, pool, rewards, width)
    for index, reward in ipairs(rewards) do
        local row = read_pool_row(pool, index)
        row.reward = reward
        row:SetSize(width, VGA.Scale.read_draft_size(ROW))
        VGA.ItemRow.update(row, { item = { icon = reward.icon, id = reward.link, name = reward.name, quality = reward.quality, count = reward.count, sub = reward.sub, choosable = card.mode == "complete" }, left = VGA.Scale.read_size(-2), right = width })
        VGA.ItemRow.update(row, { chosen = false })
        row:Show()
        rows[#rows + 1] = { row }
    end
    for index = #rewards + 1, #pool do pool[index]:Hide() end
end

local function read_sign()
    local colour = addon.read_quest_colour(GetQuestID and GetQuestID())
    if card.mode == "detail" then return VGA.Sign.read_picture("offer", colour) end
    if card.mode == "progress" and not (IsQuestCompletable and IsQuestCompletable()) then return VGA.Sign.read_picture("question", "silver") end
    return VGA.Sign.read_picture("question", colour)
end

local function read_state_tag()
    local texts = VGA.TEXTS
    if card.mode == "detail" then return { kind = "green", word = texts.quest_available } end
    if card.mode == "complete" or (IsQuestCompletable and IsQuestCompletable()) then return { kind = "gold", word = texts.quest_hand_in } end
    return nil
end

local function update_heading(width)
    local new = read_state_tag()
    card.heading:SetSize(width, VGA.Scale.read_draft_size(TITLE_ROW))
    local mark = addon.read_quest_mark(GetQuestID and GetQuestID())
    local name = addon.read_marked_title(GetTitleText and GetTitleText() or "", mark, card.heading.name)
    VGA.ItemRow.update(card.heading, { item = { icon = VGA.MEDIA .. read_sign(), name = name, quality = 1, tag = new }, left = 0, right = width })
end

local function update_objectives(rows, width)
    local words = card.mode == "detail" and GetObjectiveText and GetObjectiveText() or ""
    card.objectives:SetShown(words ~= "")
    if words == "" then return end
    card.goals:SetFontObject(VGA.Face.read_font("small"))
    card.goals:SetWidth(width)
    card.goals:SetText(words)
    VGA.Section.update(card.objectives, { heading = VGA.TEXTS.quest_objectives, rows = { { card.goals } }, width = width })
    rows[#rows + 1] = { card.objectives }
end

local function update_rewards(rows, width, choices, fixed)
    local laid = {}
    write_rewards(laid, card.choices, choices, width)
    write_rewards(laid, card.fixed, fixed, width)
    card.rewards:SetShown(#laid > 0)
    if #laid == 0 then return end
    local texts = VGA.TEXTS
    VGA.Section.update(card.rewards, { heading = #choices > 1 and (card.mode == "detail" and texts.quest_offered or texts.quest_choose) or texts.quest_rewards, rows = laid, width = width })
    rows[#rows + 1] = { card.rewards }
end

local function update_gains(rows, width, rewarding)
    local copper = rewarding and GetRewardMoney and GetRewardMoney() or 0
    local xp = rewarding and GetRewardXP and GetRewardXP() or 0
    card.money:SetShown(copper > 0)
    card.xp:SetShown(xp > 0)
    card.gains:SetShown(copper + xp > 0)
    VGA.Money.update(card.money, { copper = copper or 0 })
    VGA.Chip.update(card.xp, { kind = "gold", arrow = false, figure = (string.format(VGA.TEXTS.xp_points, xp)) or "" })
    if copper + xp == 0 then return end
    VGA.Grid.update(card.gains_grid, { rows = { { card.money, card.xp } }, width = width or false, start = 0 })
    card.gains:SetSize(width, math.max(card.xp:GetHeight(), card.money:GetHeight()))
    rows[#rows + 1] = { card.gains }
end

local function read_gains_height(width)
    for _, part in ipairs({ card.heading, card.objectives, card.rewards }) do part:Hide() end
    write_rewards({}, card.choices, {}, width)
    write_rewards({}, card.fixed, {}, width)
    local rows = {}
    update_gains(rows, width, true)
    VGA.Grid.update(card.bare_grid, { rows = rows, width = width or false, start = 0 })
    local _, height = VGA.Grid.read_size(card.bare_grid)
    card:SetSize(width, height)
    VGA.Group.update(card, { bare = true })
    return height
end

local function read_card_height(_, width)
    local rewarding = card.mode ~= "progress"
    local choices = rewarding and read_rewards("choice", GetNumQuestChoices and GetNumQuestChoices() or 0) or {}
    local fixed = rewarding and read_rewards("reward", GetNumQuestRewards and GetNumQuestRewards() or 0) or {}
    if card.mode == "complete" and #choices + #fixed == 0 then return read_gains_height(width) end
    VGA.Group.update(card, { bare = false })
    card.heading:Show()
    local inner = width - 2 * VGA.Scale.read_draft_size(PAD)
    update_heading(inner)
    local rows = { { card.heading } }
    update_objectives(rows, inner)
    update_rewards(rows, inner, choices, fixed)
    update_gains(rows, inner, rewarding)
    VGA.Grid.update(card.grid, { rows = rows, width = width or false, start = 0 })
    local _, height = VGA.Grid.read_size(card.grid)
    card:SetSize(width, height)
    VGA.Group.update(card)
    update_choice_marks()
    return height
end

local function create_card(parent)
    card = VGA.Group.create(parent)
    card.choices, card.fixed, card.chosen = {}, {}, 0
    card.heading = VGA.ItemRow.create(card, {})
    card.objectives = VGA.Section.create(card, { gap = GAP })
    card.goals = VGA.Text.create(card.objectives, { kind = "small", colour = colours.label })
    card.goals:SetJustifyH("LEFT")
    card.goals:SetWordWrap(true)
    card.rewards = VGA.Section.create(card, { gap = GAP })
    card.gains = CreateFrame("Frame", nil, card)
    card.xp = VGA.Chip.create(card.gains)
    card.money = VGA.Money.create(card.gains, { colour = colours.ink })
    card.gains_grid = VGA.Grid.create(card.gains, { columns = { "rest", "auto" }, gap = 10, row = 0, x = { "right", "left" } })
    card.grid = VGA.Grid.create(card, { columns = { "rest" }, padding = { PAD, PAD, PAD, PAD }, row = 0, row_gap = GAP, y = "top" })
    card.bare_grid = VGA.Grid.create(card, { columns = { "rest" }, row = 0, y = "top" })
end

local function read_words(mode)
    if mode == "progress" then return GetProgressText and GetProgressText() or "" end
    if mode == "complete" then return GetRewardText and GetRewardText() or "" end
    return GetQuestText and GetQuestText() or ""
end

local function render_accepted()
    AcceptQuest()
end

local function render_declined()
    if DeclineQuest then DeclineQuest() end
end

local function render_continued()
    CompleteQuest()
end

local function render_rewarded()
    if (GetNumQuestChoices and GetNumQuestChoices() or 0) > 1 and card.chosen == 0 then return end
    GetQuestReward(card.chosen > 0 and card.chosen or 1)
end

local function render_back()
    addon.read_talk_window():Hide()
end

local function read_foot(mode)
    local texts = VGA.TEXTS
    if mode == "detail" then return { plain = texts.quest_decline, on_plain = render_declined, gold = texts.quest_accept, on_gold = render_accepted } end
    if mode == "progress" then return { plain = texts.close, on_plain = render_back, gold = texts.quest_continue, on_gold = render_continued, ready = (IsQuestCompletable and IsQuestCompletable()) or false } end
    return { plain = texts.cancel, on_plain = render_back, gold = texts.quest_complete, on_gold = render_rewarded, ready = (GetNumQuestChoices and GetNumQuestChoices() or 0) <= 1 }
end

local HEADINGS = { detail = "talk_quest_new", progress = "talk_quest_progress", complete = "talk_quest_complete" }

local function render_mode(mode)
    if not card then create_card(addon.read_talk_window().options) end
    card.mode, card.chosen = mode, 0
    local talk = addon.render_talk_opened({ foot = read_foot(mode), card = { frame = card, lay = read_card_height, heading = VGA.TEXTS[HEADINGS[mode]] } })
    talk.choices, talk.xp = card.choices, card.xp
    addon.write_talk_figure(read_words(mode))
    addon.update_talk()
end

local function render_detail()
    if addon.update_quest_auto("detail") then return end
    render_mode("detail")
end

local function render_progress()
    if addon.update_quest_auto("progress") then return end
    render_mode("progress")
end

local function render_complete()
    if addon.update_quest_auto("complete") then return end
    render_mode("complete")
end

local HEARD = { QUEST_DETAIL = render_detail, QUEST_PROGRESS = render_progress, QUEST_COMPLETE = render_complete, QUEST_FINISHED = addon.update_talk_ending }

local events = CreateFrame("Frame")
VGA.Events.update(events, { "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_FINISHED" })
events:SetScript("OnEvent", function(_, event) VGA.Safely.update("quest " .. event, HEARD[event]) end)
