-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: the pets of the damage meter (K1356): the game counts a pet's damage into its owner's and gives the pet no entry of its own, but every spell of a source names the creature that cast it (DamageMeterCombatSpell.creatureName, read in Forever's API documentation). addon.read_meter_pets sorts a source's spells into its pets - one per creature name, with the sum of its spells' amounts and of their amounts per second - and the spells left to the owner; a spell whose name or figures are secret stays with the owner. addon.read_meter_ranked lays pets and spells in one list by the height of their amounts, for the view alone (K1358); where a spell's figure is secret nothing is sorted and the pets stand first. addon.write_meter_measure keeps what the game told of the own spells' creature names in the store »measures« (meter_pet), read from the PC's saved variables - in a session the reading with the most named spells stays -, since whether Forever fills the name was not measured when this was built.

-- {K1358} {K1356}

local _, addon = ...
local VGA = LibVGA
local most_named

local function check_secret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

local function check_named(spell)
    local name = spell.creatureName
    if name == nil or check_secret(name) or check_secret(spell.totalAmount) or check_secret(spell.amountPerSecond) then return false end
    return name ~= ""
end

function addon.read_meter_pets(spells)
    local pets, rest, found = {}, {}, {}
    for _, spell in ipairs(spells) do
        local pet = check_named(spell) and (found[spell.creatureName] or { name = spell.creatureName, totalAmount = 0, amountPerSecond = 0 })
        if pet then
            if not found[pet.name] then pets[#pets + 1] = pet end
            found[pet.name] = pet
            pet.totalAmount, pet.amountPerSecond = pet.totalAmount + spell.totalAmount, pet.amountPerSecond + (spell.amountPerSecond or 0)
        else
            rest[#rest + 1] = spell
        end
    end
    return pets, rest
end

local function check_ahead(first, second)
    return first.totalAmount > second.totalAmount
end

function addon.read_meter_ranked(pets, rest)
    local ranked = {}
    local plain = #pets > 0
    for _, pet in ipairs(pets) do ranked[#ranked + 1] = pet end
    for _, part in ipairs(rest) do
        ranked[#ranked + 1] = part
        plain = plain and not check_secret(part.totalAmount)
    end
    if plain then table.sort(ranked, check_ahead) end
    return ranked
end

function addon.write_meter_measure(spells)
    local pets, rest = addon.read_meter_pets(spells)
    local named = #spells - #rest
    if #spells == 0 or (most_named and named <= most_named) then return end
    most_named = named
    local pet = UnitExists and UnitExists("pet") and "yes" or "no"
    VGA.Settings.write_store("measures", "meter_pet", string.format("spells %d, with a creature's name %d, pets %d, pet there %s", #spells, named, #pets, pet))
end
