-- "Vanilla crafting tabs" startup setting (off by default).
--
-- Undoes the Dimensional Engineering crafting tabs so the menu looks like the
-- base game:
--   1. Items, fluids and recipes that were moved into one of our rows go back to
--      the row and order they had before Dimensional Engineering loaded
--      (recorded by prototypes/vanilla-sort-snapshot.lua).
--   2. Our own items (tiers 2-10 and so on) move to the row of their vanilla
--      version and sort right after it.
--   3. Our rows that still hold something (items with no vanilla version, or
--      anything a later mod puts there) move into the base game tab that fits,
--      after the vanilla rows. Our tabs end up empty and the game hides them.

local snapshot = DimensionalEngineeringVanillaSort
if not snapshot then
    return
end

local PREFIX = "dimensional-engineering-"

-- Where each of our tabs goes. A tab not listed, or a target the game does not
-- have, falls back to "production".
local TARGET_GROUP = {
    ["armor"] = "combat",
    ["defense"] = "combat",
    ["equipment"] = "combat",
    ["vehicles"] = "logistics",
    ["transport"] = "logistics",
    ["logistic"] = "logistics",
    ["trains"] = "logistics",
    ["decoration"] = "logistics",
    ["energy"] = "production",
    ["nuclear"] = "production",
    ["mining"] = "production",
    ["module"] = "production",
    ["liquid"] = "production",
    ["plates"] = "intermediate-products",
    ["intermediate"] = "intermediate-products",
    ["nauvis"] = "production",
    ["vulcanus"] = "production",
    ["gleba"] = "production",
    ["fulgora"] = "production",
    ["aquilo"] = "production",
    ["yeters"] = "production",
    ["orbit"] = "space",
}

-- Our tabs: every item group that did not exist before Dimensional Engineering.
local ourGroups = {}
for name in pairs(data.raw["item-group"]) do
    if not snapshot.groups[name] then
        ourGroups[name] = true
    end
end

local ourSubgroups = {}
for name, subgroup in pairs(data.raw["item-subgroup"]) do
    if ourGroups[subgroup.group] then
        ourSubgroups[name] = true
    end
end

local function inOurRow(prototype)
    return prototype.subgroup ~= nil and ourSubgroups[prototype.subgroup] == true
end

local sortedTypes = {}
for typeName in pairs(snapshot.prototypes) do
    sortedTypes[#sortedTypes + 1] = typeName
end
table.sort(sortedTypes)

local function setPlace(prototype, place)
    prototype.subgroup = place.subgroup or nil
    prototype.order = place.order or nil
end

-- 1. Vanilla (and earlier mods') prototypes back to where they were.
for _, typeName in ipairs(sortedTypes) do
    local recorded = snapshot.prototypes[typeName]
    for name, prototype in pairs(data.raw[typeName] or {}) do
        local place = recorded[name]
        if place and inOurRow(prototype) then
            setPlace(prototype, place)
        end
    end
end

-- 2. Our items next to their vanilla version.
local itemTypes = {}
for typeName in pairs(defines.prototypes.item) do
    itemTypes[#itemTypes + 1] = typeName
end
table.sort(itemTypes)

-- Vanilla items, by name, with the place they had before we loaded.
local vanillaItems = {}
for _, typeName in ipairs(itemTypes) do
    for name, place in pairs(snapshot.prototypes[typeName] or {}) do
        vanillaItems[name] = place
    end
end

-- Which item places each entity, and which entity upgrades into each entity.
local itemForEntity = {}
for _, typeName in ipairs(itemTypes) do
    for name, item in pairs(data.raw[typeName] or {}) do
        if type(item.place_result) == "string" then
            itemForEntity[item.place_result] = itemForEntity[item.place_result] or name
        end
    end
end

local upgradesFrom = {}
for typeName in pairs(defines.prototypes.entity) do
    for name, entity in pairs(data.raw[typeName] or {}) do
        if type(entity.next_upgrade) == "string" then
            upgradesFrom[entity.next_upgrade] = name
        end
    end
end

-- The vanilla item this item is a higher tier of: first by walking the
-- building's upgrade chain back, then by name (dimensional-engineering-x-05 -> x).
local function vanillaVersion(name, item)
    local entity = type(item.place_result) == "string" and item.place_result or nil
    local seen = {}
    while entity and not seen[entity] do
        seen[entity] = true
        entity = upgradesFrom[entity]
        local itemName = entity and itemForEntity[entity]
        if itemName and vanillaItems[itemName] then
            return vanillaItems[itemName]
        end
    end

    if string.sub(name, 1, #PREFIX) == PREFIX then
        local base = string.gsub(string.sub(name, #PREFIX + 1), "%-%d+$", "")
        if vanillaItems[base] then
            return vanillaItems[base]
        end
    end
    return nil
end

local movedItems = {}
for _, typeName in ipairs(itemTypes) do
    for name, item in pairs(data.raw[typeName] or {}) do
        if not vanillaItems[name] and inOurRow(item) then
            local place = vanillaVersion(name, item)
            if place and place.subgroup and not ourSubgroups[place.subgroup] then
                item.subgroup = place.subgroup
                item.order = (place.order or "") .. "-" .. name
                movedItems[name] = item
            end
        end
    end
end

-- A recipe named like a moved item and pinned to one of our rows follows it.
for name, recipe in pairs(data.raw.recipe) do
    local item = movedItems[name]
    if item and inOurRow(recipe) then
        recipe.subgroup = item.subgroup
        recipe.order = item.order
    end
end

-- 3. Whatever is left in our rows moves, row and all, into a base game tab.
for name in pairs(ourSubgroups) do
    local subgroup = data.raw["item-subgroup"][name]
    local target = TARGET_GROUP[subgroup.group]
    if not (target and data.raw["item-group"][target]) then
        target = "production"
    end
    subgroup.group = target
    subgroup.order = "z-" .. (subgroup.order or "") .. "-" .. name
end
