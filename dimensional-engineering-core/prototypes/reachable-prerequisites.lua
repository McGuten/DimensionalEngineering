-- Every Dimensional Engineering technology must have, somewhere up its
-- prerequisite chain, the technology that unlocks each science pack it costs
-- and each ingredient of the recipes it unlocks. Otherwise the tree shows it as
-- available long before it can be researched, or unlocks something that cannot be
-- built yet.
-- Only the missing links are added, so later tiers inherit them from earlier
-- ones. Technologies of the base game and other mods are left alone.

local PREFIX = "dimensional-engineering-"
local technologies = data.raw.technology

local function sortedKeys(map)
    local keys = {}
    for key in pairs(map) do
        keys[#keys + 1] = key
    end
    table.sort(keys)
    return keys
end

local technologyNames = sortedKeys(technologies)

-- Everything some technology is paid with
local isSciencePack = {}
for _, name in ipairs(technologyNames) do
    local unit = technologies[name].unit
    for _, ingredient in ipairs(unit and unit.ingredients or {}) do
        isSciencePack[ingredient[1] or ingredient.name] = true
    end
end

-- recipe -> technologies that unlock it
local unlockedBy = {}
for _, name in ipairs(technologyNames) do
    local technology = technologies[name]
    if not technology.hidden and technology.enabled ~= false then
        for _, effect in ipairs(technology.effects or {}) do
            if effect.type == "unlock-recipe" and effect.recipe then
                unlockedBy[effect.recipe] = unlockedBy[effect.recipe] or {}
                table.insert(unlockedBy[effect.recipe], name)
            end
        end
    end
end

-- Ingredients that can be had without a recipe need no technology: whatever is
-- mined, harvested, pumped, caught in space or left behind by a spoiled item.
local isGathered = {}
local function addGathered(minable)
    if not minable then
        return
    end
    if minable.result then
        isGathered[minable.result] = true
    end
    for _, result in pairs(minable.results or {}) do
        isGathered[result.name or result[1]] = true
    end
end
for _, prototypeType in ipairs({ "resource", "tree", "plant", "simple-entity", "fish", "asteroid-chunk" }) do
    for _, prototype in pairs(data.raw[prototypeType] or {}) do
        addGathered(prototype.minable)
    end
end
for _, tile in pairs(data.raw.tile) do
    if tile.fluid then
        isGathered[tile.fluid] = true
    end
end
for _, prototypeType in ipairs({ "item", "capsule", "ammo", "module" }) do
    for _, item in pairs(data.raw[prototypeType] or {}) do
        if item.spoil_result then
            isGathered[item.spoil_result] = true
        end
    end
end

-- item, fluid or science pack -> technologies that unlock it (false when it needs none)
local itemTechnologies = {}
-- item or fluid -> the technology that unlocks the recipe named after it, the
-- natural one to ask for when several would do
local mainTechnology = {}
for recipeName, recipe in pairs(data.raw.recipe) do
    for _, result in pairs(recipe.results or {}) do
        local item = result.name
        if item and (isSciencePack[item] or not isGathered[item]) and not string.find(recipeName, "recycling", 1, true) then
            if recipe.enabled ~= false then
                itemTechnologies[item] = false
            elseif itemTechnologies[item] ~= false then
                itemTechnologies[item] = itemTechnologies[item] or {}
                for _, name in ipairs(unlockedBy[recipeName] or {}) do
                    itemTechnologies[item][name] = true
                    if recipeName == item and not mainTechnology[item] then
                        mainTechnology[item] = name
                    end
                end
            end
        end
    end
end

local function isAncestor(candidate, name)
    local visited = {}
    local pending = { name }
    while #pending > 0 do
        local current = table.remove(pending)
        if current == candidate then
            return true
        end
        if not visited[current] then
            visited[current] = true
            local technology = technologies[current]
            for _, prerequisite in ipairs(technology and technology.prerequisites or {}) do
                pending[#pending + 1] = prerequisite
            end
        end
    end
    return false
end

-- The one the others build on (uranium processing before Kovarex)
local function earliest(names)
    local chosen = names[1]
    for _, name in ipairs(names) do
        if name ~= chosen and isAncestor(name, chosen) then
            chosen = name
        end
    end
    return chosen
end

-- Science packs first, then the ingredients of what it unlocks
local function neededBy(technology)
    local needed, seen = {}, {}
    local function add(item)
        if not seen[item] then
            seen[item] = true
            needed[#needed + 1] = item
        end
    end

    for _, ingredient in ipairs(technology.unit.ingredients or {}) do
        add(ingredient[1] or ingredient.name)
    end
    for _, effect in ipairs(technology.effects or {}) do
        local recipe = effect.type == "unlock-recipe" and data.raw.recipe[effect.recipe]
        for _, ingredient in ipairs(recipe and recipe.ingredients or {}) do
            add(ingredient.name)
        end
    end
    return needed
end

local done = {}
local function complete(name)
    if done[name] or not technologies[name] then
        return
    end
    done[name] = true

    local technology = technologies[name]
    -- Earlier tiers first, so this one only gets what they do not give it
    for _, prerequisite in ipairs(technology.prerequisites or {}) do
        complete(prerequisite)
    end

    if string.sub(name, 1, #PREFIX) ~= PREFIX or not technology.unit then
        return
    end

    local missing = {}
    for _, item in ipairs(neededBy(technology)) do
        local candidates = itemTechnologies[item]
        if candidates and next(candidates) then
            local names = sortedKeys(candidates)
            local covered = false
            for _, candidate in ipairs(names) do
                covered = covered or isAncestor(candidate, name)
            end
            if not covered then
                local chosen = candidates[item] and item or mainTechnology[item] or earliest(names)
                -- Never close a loop in the tree
                if not isAncestor(name, chosen) then
                    missing[#missing + 1] = chosen
                end
            end
        end
    end

    for index, candidate in ipairs(missing) do
        local implied = false
        for otherIndex, other in ipairs(missing) do
            if index ~= otherIndex and (candidate ~= other and isAncestor(candidate, other)
                or candidate == other and otherIndex < index) then
                implied = true
                break
            end
        end
        if not implied then
            technology.prerequisites = technology.prerequisites or {}
            table.insert(technology.prerequisites, candidate)
        end
    end
end

for _, name in ipairs(technologyNames) do
    complete(name)
end
