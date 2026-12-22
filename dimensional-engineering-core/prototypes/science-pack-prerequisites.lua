-- Every Dimensional Engineering technology must have, somewhere up its
-- prerequisite chain, the technology that unlocks each science pack it costs.
-- Otherwise the tree shows it as available long before it can be researched.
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

-- science pack -> technologies that unlock it (false when it needs none)
local packTechnologies = {}
for recipeName, recipe in pairs(data.raw.recipe) do
    for _, result in pairs(recipe.results or {}) do
        local item = result.name
        if item and isSciencePack[item] and not string.find(recipeName, "recycling", 1, true) then
            if recipe.enabled ~= false then
                packTechnologies[item] = false
            elseif packTechnologies[item] ~= false then
                packTechnologies[item] = packTechnologies[item] or {}
                for _, name in ipairs(unlockedBy[recipeName] or {}) do
                    packTechnologies[item][name] = true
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
    for _, ingredient in ipairs(technology.unit.ingredients or {}) do
        local pack = ingredient[1] or ingredient.name
        local candidates = packTechnologies[pack]
        if candidates and next(candidates) then
            local names = sortedKeys(candidates)
            local covered = false
            for _, candidate in ipairs(names) do
                covered = covered or isAncestor(candidate, name)
            end
            if not covered then
                local chosen = candidates[pack] and pack or names[1]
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
