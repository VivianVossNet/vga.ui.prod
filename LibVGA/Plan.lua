-- Copyright 2026 Vivian Voss. Code by Vivian Voss. Licensed under the BSD-3-Clause.
-- SPDX-License-Identifier: BSD-3-Clause
-- Scope: LibVGA's plan (K1115, K1121): how every object takes what it is told. An object lists the fields of its plan once, in the constant PLAN, in the order they are applied - each entry the field's name, its type and the one function that sets it. update applies the fields a plan names, each by its own function, and leaves the others as they are; update_kept keeps the named fields on the object, for an object whose fields depend on one another and are laid together by one function of its own. A field without a function is read when the object is made. A call without a plan names nothing and changes nothing.

-- {K1121} {K1115}

local VGA = LibVGA
VGA.Plan = {}

function VGA.Plan.update(object, plan, fields)
    if not plan then return end
    for _, field in ipairs(fields) do
        local value = plan[field[1]]
        if value ~= nil and field[3] then field[3](object, value) end
    end
end

function VGA.Plan.update_kept(object, plan, fields)
    object.plan = object.plan or {}
    if not plan then return end
    for _, field in ipairs(fields) do
        local value = plan[field[1]]
        if value ~= nil then object.plan[field[1]] = value end
    end
end
