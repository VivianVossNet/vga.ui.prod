-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: whether a quest item in the bags has served every quest it is for, so its slot shows a red »X« where the gold question mark stands and the player knows it may go (K1590, manual/view/vga-bags-quest-done.html): the quests an item serves are Questie's (addon.read_questie_item_quests); an item is spent where Questie names at least one, the game counts every one handed in (C_QuestLog.IsQuestFlaggedCompleted) and none is in the log (C_QuestLog.GetLogIndexForQuestID). Without Questie nothing is spent; our own quest book takes Questie's place later. One task: tell a spent quest item.

-- {K1590}

local _, addon = ...

local function check_quest_over(quest)
    return C_QuestLog.IsQuestFlaggedCompleted(quest) and not C_QuestLog.GetLogIndexForQuestID(quest)
end

function addon.check_item_spent(item)
    local quests = item and addon.read_questie_item_quests(item)
    if not quests or #quests == 0 then return false end
    for _, quest in ipairs(quests) do
        if not check_quest_over(quest) then return false end
    end
    return true
end
