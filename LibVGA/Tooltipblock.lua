-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's tooltip block, as the accepted catalogue names it (manual/view/vga-catalogue.html, K0775) after the grid's draft (manual/view/vga-grid.html, K0736): the room our parts take in one of the game's tooltips - a head above the game's lines, a foot below them - kept so that no line of the game's ever lies under ours and no room stays empty. Both are kept through the tooltip's bottom padding, added to whatever the game itself sets and laid again whenever the game reckons its padding anew, the tooltip shows or its size changes - the game sizes a tooltip only after its lines are written, so a foot laid by the tooltip's width is laid again with the final one (K0904); the head's room is made by moving the game's first line down by the head's height, its other lines following it, never by the top padding, which the game drops (K0780). Cleared with the tooltip, the padding and the first line go back. Its owner names a part's height and, where it lays its own pieces in the foot, what lays them, told the game's own bottom padding each time. The foot holds several owners' pieces stacked in a fixed order, each a layer of its own with a rank - the lowest rank highest, nearest the game's lines - and a height; each is told how far above the tooltip's bottom its pieces begin, the game's padding and the layers beneath added, or names a frame of its own that the block lays there across the tooltip, for its owner to fill by LibVGA's grid (VGA.TooltipBlock.update_foot, K0900): the pinned badge above vga.auctions' accordions. The tooltip is as wide as its longest text: every foot part names the width it needs (update_foot's width), the block sets the tooltip's least width to the widest of them and back to none when it is cleared, and no user sets the width itself (K1277).

-- {K1277} {K1198} {K1163} {K1152} {K1151} {K0904} {K0900} {K0780} {K0744} {K0754} {K0775} {K0736}

local VGA = LibVGA
VGA.TooltipBlock = {}
local LINE = { "TOPLEFT", nil, "TOPLEFT", 10, -10 }
local blocks = setmetatable({}, { __mode = "k" })

local function check_kept(value, kept)
    return kept ~= nil and math.abs(value - kept) < 0.5
end

local function check_plain(value)
    return not (issecretvalue and issecretvalue(value))
end

local function read_first_line(tip)
    local name = tip:GetName()
    return name and _G[name .. "TextLeft1"]
end

local function read_line_point(block, line)
    if block.line_point then return block.line_point end
    local point, relative, relative_point, x, y = line:GetPoint(1)
    if point and check_plain(x) and check_plain(y) then
        block.line_point = { point, relative, relative_point, x, y }
    else
        block.line_point = { LINE[1], block.tip, LINE[3], LINE[4], LINE[5] }
    end
    return block.line_point
end

local function update_first_line(block, drop)
    local line = read_first_line(block.tip)
    if not line then return end
    local point = read_line_point(block, line)
    line:ClearAllPoints()
    line:SetPoint(point[1], point[2], point[3], point[4], point[5] - drop)
end

local function update_room(block)
    local tip = block.tip
    if block.head == 0 and block.foot == 0 then return end
    local width, height, left, top = tip:GetPadding()
    if not check_kept(height, block.padded) then block.base = height end
    block.padded = block.base + block.foot + block.head
    if not check_kept(height, block.padded) then tip:SetPadding(width, block.padded, left or 0, top or 0) end
    update_first_line(block, block.head)
    for _, lay in pairs(block.layers) do lay(tip, block.base) end
    local rise = block.base
    for index = #block.feet, 1, -1 do
        local layer = block.feet[index]
        if layer.lay then layer.lay(tip, rise) end
        if layer.frame then
            layer.frame:ClearAllPoints()
            layer.frame:SetPoint("BOTTOMLEFT", tip, "BOTTOMLEFT", 0, rise)
            layer.frame:SetPoint("BOTTOMRIGHT", tip, "BOTTOMRIGHT", 0, rise)
            layer.frame:SetHeight(layer.height)
        end
        rise = rise + layer.height
    end
end

local function update_room_safely(tip)
    if blocks[tip] then VGA.Safely.update("tooltip block", update_room, blocks[tip]) end
end

local function update_least_width(block)
    local tip, widest = block.tip, 0
    if not tip.SetMinimumWidth then return end
    for _, layer in ipairs(block.feet) do widest = math.max(widest, layer.width or 0) end
    if widest == 0 and not block.widened then return end
    tip:SetMinimumWidth(math.ceil(widest))
    block.widened = widest > 0
end

local function update_cleared(block)
    local tip = block.tip
    if block.padded then
        local width, height, left, top = tip:GetPadding()
        if check_kept(height, block.padded) then tip:SetPadding(width, block.base or 0, left or 0, top or 0) end
    end
    if block.head > 0 then update_first_line(block, 0) end
    block.head, block.foot, block.padded, block.base = 0, 0, nil, nil
    for part in pairs(block.layers) do block.layers[part] = nil end
    for index = #block.feet, 1, -1 do
        block.spare[#block.spare + 1] = block.feet[index]
        block.feet[index] = nil
    end
    update_least_width(block)
end

local function update_cleared_safely(tip)
    VGA.Safely.update("tooltip block cleared", update_cleared, blocks[tip])
end

function VGA.TooltipBlock.create(tip)
    if blocks[tip] then return blocks[tip] end
    blocks[tip] = { tip = tip, head = 0, foot = 0, layers = {}, feet = {}, spare = {} }
    tip:HookScript("OnTooltipCleared", update_cleared_safely)
    tip:HookScript("OnShow", update_room_safely)
    tip:HookScript("OnSizeChanged", update_room_safely)
    return blocks[tip]
end

local function update_part_height(block, height)
    block[block.plan.part] = height
end

local function update_part_layer(block, lay)
    block.layers[block.plan.part] = lay
end

VGA.TooltipBlock.PLAN = {
    { "part", "string" },
    { "rank", "number" },
    { "height", "number", update_part_height },
    { "lay", "function", update_part_layer },
    { "frame", "frame" },
    { "width", "number" },
}

function VGA.TooltipBlock.update(tip, plan)
    local block = VGA.TooltipBlock.create(tip)
    VGA.Plan.update_kept(block, plan, VGA.TooltipBlock.PLAN)
    VGA.Plan.update(block, plan, VGA.TooltipBlock.PLAN)
    update_room(block)
end

local function check_rank_before(one, other)
    return one.rank < other.rank
end

local function read_foot(block, rank)
    for _, layer in ipairs(block.feet) do
        if layer.rank == rank then return layer end
    end
    local layer = table.remove(block.spare) or {}
    layer.rank, layer.height, layer.lay, layer.frame, layer.width = rank, 0, nil, nil, nil
    block.feet[#block.feet + 1] = layer
    return layer
end

function VGA.TooltipBlock.update_foot(tip, plan)
    local block = VGA.TooltipBlock.create(tip)
    local layer = read_foot(block, plan.rank)
    if plan.height ~= nil then layer.height = plan.height end
    if plan.lay ~= nil then layer.lay = plan.lay end
    if plan.frame ~= nil then layer.frame = plan.frame end
    if plan.width ~= nil then layer.width = plan.width end
    table.sort(block.feet, check_rank_before)
    block.foot = 0
    for _, each in ipairs(block.feet) do block.foot = block.foot + each.height end
    update_least_width(block)
    update_room(block)
end

if hooksecurefunc and GameTooltip_CalculatePadding then hooksecurefunc("GameTooltip_CalculatePadding", update_room_safely) end
