-- Factorio stores slot counts and item amounts in 16 bits. With the machine work or
-- recipe factor near their maximum the last tiers (armor, wagons, roboports, turret
-- recipes...) go over it and the game would not load.
local SLOT_FIELDS = {
    "inventory_size", "inventory_size_bonus", "trash_inventory_size",
    "robot_slots_count", "material_slots_count"
}
local MAX_UINT16 = 65535
for _, prototypes in pairs(data.raw) do
    for name, prototype in pairs(prototypes) do
        if string.sub(name, 1, 24) == "dimensional-engineering-" then
            for _, field in ipairs(SLOT_FIELDS) do
                if type(prototype[field]) == "number" and prototype[field] > MAX_UINT16 then
                    prototype[field] = MAX_UINT16
                end
            end
        end
    end
end

-- Cost and crafting time settings, for every recipe of the family. It also keeps the
-- ingredients under the limit.
require("lib.costs.recipe-multipliers")

for name, recipe in pairs(data.raw.recipe) do
    if string.sub(name, 1, 24) == "dimensional-engineering-" then
        for _, list in ipairs({ recipe.ingredients or {}, recipe.results or {} }) do
            for _, entry in pairs(list) do
                if entry.type == "item" and entry.amount and entry.amount > MAX_UINT16 then
                    entry.amount = MAX_UINT16
                end
            end
        end
    end
end

-- The memory an agricultural tower needs grows with the square of its radius: at the
-- maximum work factor T10 alone used up all the RAM. The default T10 is about 120.
local MAX_AGRICULTURAL_RADIUS = 1000
for name, tower in pairs(data.raw["agricultural-tower"] or {}) do
    if string.sub(name, 1, 24) == "dimensional-engineering-" and tower.radius > MAX_AGRICULTURAL_RADIUS then
        tower.radius = MAX_AGRICULTURAL_RADIUS
    end
end

-- Technologies with the same order are listed by name, and "-10" goes before "-2".
-- Ending the order with a padded number keeps the levels in sequence.
for name, tech in pairs(data.raw.technology) do
    local family, level = string.match(name, "^(dimensional%-engineering%-.+)%-(%d+)$")
    if family then
        tech.order = string.format("%s-%03d", tech.order or family, tonumber(level))
    end
end

-- Order sort (skipped when the player keeps the vanilla crafting tabs)
local vanillaCraftingTabs = settings.startup["dimensional-engineering-vanilla-crafting-tabs"].value
if not vanillaCraftingTabs then
    require("prototypes.item-sort-changes")
end

-- Register & propagate compound recipe-categories (e.g. "cryogenics-or-assembling")
require("prototypes.recipe-categories-compat")

function table.contains(table, element)
    for _, value in pairs(table) do
        if value == element then
            return true
        end
    end
    return false
end

local menu_simulations = data.raw["utility-constants"]["default"].main_menu_simulations

require("prototypes.menu-simulations.apply")(menu_simulations)

local prerequisiteAliases = {
    ["advanced-electronics"] = "advanced-circuit",
    ["refined-concrete"] = "concrete"
}

local recipeToTechnologyCache = {}

local function getTechnologyForRecipe(recipeName)
    if recipeToTechnologyCache[recipeName] ~= nil then
        return recipeToTechnologyCache[recipeName]
    end

    for technologyName, technology in pairs(data.raw.technology) do
        if technology.effects then
            for _, effect in ipairs(technology.effects) do
                if effect.type == "unlock-recipe" and effect.recipe == recipeName then
                    recipeToTechnologyCache[recipeName] = technologyName
                    return technologyName
                end
            end
        end
    end

    recipeToTechnologyCache[recipeName] = false
    return nil
end

local function resolveTechnologyPrerequisite(prerequisite)
    if data.raw.technology[prerequisite] then
        return prerequisite
    end

    local alias = prerequisiteAliases[prerequisite]
    if alias and data.raw.technology[alias] then
        return alias
    end

    if data.raw.recipe[prerequisite] then
        return getTechnologyForRecipe(prerequisite)
    end

    return nil
end

for technologyName, technology in pairs(data.raw.technology) do
    if technology.prerequisites then
        local normalizedPrerequisites = {}

        for _, prerequisite in ipairs(technology.prerequisites) do
            local resolvedPrerequisite = resolveTechnologyPrerequisite(prerequisite)

            if resolvedPrerequisite and resolvedPrerequisite ~= technologyName and
                not table.contains(normalizedPrerequisites, resolvedPrerequisite) then
                table.insert(normalizedPrerequisites, resolvedPrerequisite)
            elseif not resolvedPrerequisite then
                log("dimensional-engineering-core: dropping unknown technology prerequisite '" .. prerequisite .. "' from '" .. technologyName .. "'")
            end
        end

        technology.prerequisites = normalizedPrerequisites
    end
end

-- What a technology asks for and unlocks must be reachable through its prerequisites
require("prototypes.reachable-prerequisites")

--Stack changes
if settings.startup["dimensional-engineering-change-stack"].value then
    for _, item in pairs(data.raw.item) do
        if not item.flags or not table.contains(item.flags, "not-stackable") then
            item.stack_size = item.stack_size * settings.startup["dimensional-engineering-change-stack"].value
        end
    end
    for _, item in pairs(data.raw.ammo) do
        if not item.flags or not table.contains(item.flags, "not-stackable") then
            item.stack_size = item.stack_size * settings.startup["dimensional-engineering-change-stack"].value
        end
    end
    for _, item in pairs(data.raw["capsule"]) do
        if not item.flags or not table.contains(item.flags, "not-stackable") then
            item.stack_size = item.stack_size * settings.startup["dimensional-engineering-change-stack"].value
        end
    end
    for _, item in pairs(data.raw["module"]) do
        if not item.flags or not table.contains(item.flags, "not-stackable") then
            item.stack_size = item.stack_size * settings.startup["dimensional-engineering-change-stack"].value
        end
    end
end

-- Tree changes
if settings.startup["dimensional-engineering-tree"].value then
    for _, tree in pairs(data.raw["tree"]) do
        tree.collision_box = { { -0.02, -0.02 }, { 0.02, 0.02 } }
    end
end

-- Infinite ores
if settings.startup["dimensional-engineering-ores"].value then
    for _, ore in pairs(data.raw.resource) do
        if not ore.infinite then
            ore.infinite = true
            if settings.startup["dimensional-engineering-yield"].value then
                ore.minimum = 100
                ore.normal = 100
            else
                ore.minimum = 15
                ore.normal = 100
            end
        end
    end
end

--Player changes
-- Inventory, reach, health and healing are written only when the player has changed
-- the setting, so that what other mods do with the character is kept.
do
    local defaults = require("lib.character-defaults")
    local character = data.raw.character["character"]

    local function getChanged(name)
        local value = settings.startup[name].value
        if value ~= defaults[name] then
            return value
        end
    end

    character.inventory_size = getChanged("dimensional-engineering-change-inventory") or character.inventory_size

    local reach = getChanged("dimensional-engineering-long-reach")
    character.build_distance = reach or character.build_distance
    character.reach_distance = reach or character.reach_distance

    character.max_health = getChanged("dimensional-engineering-hp") or character.max_health
    character.healing_per_tick = getChanged("dimensional-engineering-healing") or character.healing_per_tick
end

--Light
-- Solo se cambia la luz circular alrededor del personaje. El cono de la
-- linterna (la luz "oriented") se conserva: sustituir la lista entera lo borraba.
do
    local character = data.raw.character["character"]
    local radius = settings.startup["dimensional-engineering-light-radius"].value
    local lights = character.light
    if lights == nil then
        lights = {}
    elseif lights.type or lights.size or lights.picture then
        lights = { lights }
    end
    local round = nil
    for _, light in ipairs(lights) do
        if light.type ~= "oriented" then
            round = light
            break
        end
    end
    if not round then
        round = { minimum_darkness = 0.3 }
        table.insert(lights, 1, round)
    end
    round.intensity = 0.9
    round.size = radius
    character.light = lights
end

--Mining speed
if settings.startup["dimensional-engineering-mining-speed"].value then
    data.raw.character["character"].mining_speed =
        data.raw.character["character"].mining_speed * settings.startup["dimensional-engineering-mining-speed"].value
end

--Mining range
if settings.startup["dimensional-engineering-long-mine"].value then
    data.raw.character["character"].reach_resource_distance = settings.startup["dimensional-engineering-long-mine"].value
end

-- Harder game
if not mods["Rampant"] then
    -- Enemies spawner health
    if settings.startup["dimensional-engineering-bicho-spawner-hp"].value then
        for _, item in pairs(data.raw["unit-spawner"]) do
            if item.max_health then
                item.max_health = item.max_health * settings.startup["dimensional-engineering-bicho-spawner-hp"].value
            end
        end
    end

    -- Units, worms, pentapods and demolishers. Demolisher segments repeat the
    -- health of the whole body, so they are scaled along with it.
    local enemyTypes = { "unit", "turret", "spider-unit", "segmented-unit", "segment" }
    local healthMultiplier = settings.startup["dimensional-engineering-bicho-hp"].value
    local healingMultiplier = settings.startup["dimensional-engineering-bicho-healing"].value

    for _, enemyType in ipairs(enemyTypes) do
        for _, item in pairs(data.raw[enemyType] or {}) do
            if healthMultiplier and item.max_health then
                item.max_health = item.max_health * healthMultiplier
            end
            if healingMultiplier and item.healing_per_tick then
                item.healing_per_tick = item.healing_per_tick * healingMultiplier
            end
        end
    end
end

-- Put items back in the base game crafting tabs (startup setting, off by default)
if vanillaCraftingTabs then
    require("prototypes.vanilla-crafting-tabs")
end

-- Base game icons plus the tier badge instead of the recolored tier icons
-- (startup setting, off by default)
if settings.startup["dimensional-engineering-vanilla-tier-icons"].value then
    require("prototypes.vanilla-tier-icons")
end
