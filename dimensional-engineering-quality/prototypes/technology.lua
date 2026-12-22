-------------------------------------------------------------------------------
-- Dimensional Engineering Quality - Technology prototypes
--
-- Extends the vanilla quality research chain so every added quality tier has a
-- dedicated unlock technology.
-------------------------------------------------------------------------------

local ICON_PATH = "__dimensional-engineering-quality__/graphics/icons/"
local ICON_SIZE = 64
-- In Factorio 2.1 science packs are plain items (the "tool" type is gone)
local hasCryogenicScience = data.raw["item"]["cryogenic-science-pack"]
local hasPromethiumScience = data.raw["item"]["promethium-science-pack"]
local hasYetersDiscovery = data.raw["technology"] and data.raw["technology"]["dimensional-engineering-yeters-discovery"]

local aquiloScienceIngredients = {
    { "automation-science-pack", 1 },
    { "logistic-science-pack", 1 },
    { "chemical-science-pack", 1 },
    { "production-science-pack", 1 },
    { "utility-science-pack", 1 },
    { "space-science-pack", 1 },
}

if hasCryogenicScience then
    aquiloScienceIngredients[#aquiloScienceIngredients + 1] = { "metallurgic-science-pack", 1 }
    aquiloScienceIngredients[#aquiloScienceIngredients + 1] = { "agricultural-science-pack", 1 }
    aquiloScienceIngredients[#aquiloScienceIngredients + 1] = { "electromagnetic-science-pack", 1 }
    aquiloScienceIngredients[#aquiloScienceIngredients + 1] = { "cryogenic-science-pack", 1 }
end

local promethiumScienceIngredients = table.deepcopy(aquiloScienceIngredients)
if hasPromethiumScience then
    promethiumScienceIngredients[#promethiumScienceIngredients + 1] = { "promethium-science-pack", 1 }
end

local function appendPrerequisite(technology, prerequisite)
    if not technology or not prerequisite then
        return
    end

    technology.prerequisites = technology.prerequisites or {}

    for _, existing in ipairs(technology.prerequisites) do
        if existing == prerequisite then
            return
        end
    end

    technology.prerequisites[#technology.prerequisites + 1] = prerequisite
end

local function setTechnologyIcon(technology, iconName)
    if not technology or not iconName then
        return
    end

    technology.icons = {
        {
            icon = ICON_PATH .. iconName,
            icon_size = ICON_SIZE,
        },
    }
    technology.icon = nil
    technology.icon_size = nil
end

appendPrerequisite(data.raw["technology"]["epic-quality"], "quality-module-3")
appendPrerequisite(data.raw["technology"]["legendary-quality"], "quality-module-3")

setTechnologyIcon(data.raw["technology"]["epic-quality"], "quality-epic.png")
setTechnologyIcon(data.raw["technology"]["legendary-quality"], "quality-legendary.png")

local legendaryQuality = data.raw["technology"]["legendary-quality"]
if legendaryQuality then
    legendaryQuality.unit = legendaryQuality.unit or {}
    legendaryQuality.unit.count = 10000
    legendaryQuality.unit.ingredients = table.deepcopy(aquiloScienceIngredients)
end

data:extend({
    {
        type = "technology",
        name = "dimensional-engineering-mythic-quality",
        icon = ICON_PATH .. "quality-dimensional-engineering-mythic.png",
        icon_size = ICON_SIZE,
        effects = {
            {
                type = "unlock-quality",
                quality = "dimensional-engineering-mythic",
            },
        },
        prerequisites = hasPromethiumScience and { "legendary-quality", "promethium-science-pack" } or { "legendary-quality" },
        unit = {
            count = 15000,
            ingredients = table.deepcopy(promethiumScienceIngredients),
            time = 60,
        },
    },
    {
        type = "technology",
        name = "dimensional-engineering-ascended-quality",
        icon = ICON_PATH .. "quality-dimensional-engineering-ascended.png",
        icon_size = ICON_SIZE,
        effects = {
            {
                type = "unlock-quality",
                quality = "dimensional-engineering-ascended",
            },
        },
        prerequisites = { "dimensional-engineering-mythic-quality" },
        unit = {
            count = 20000,
            ingredients = table.deepcopy(promethiumScienceIngredients),
            time = 60,
        },
    },
    {
        type = "technology",
        name = "dimensional-engineering-divine-quality",
        icon = ICON_PATH .. "quality-dimensional-engineering-divine.png",
        icon_size = ICON_SIZE,
        effects = {
            {
                type = "unlock-quality",
                quality = "dimensional-engineering-divine",
            },
        },
        prerequisites = { "dimensional-engineering-ascended-quality" },
        unit = {
            count = 25000,
            ingredients = table.deepcopy(promethiumScienceIngredients),
            time = 60,
        },
    },
    {
        type = "technology",
        name = "dimensional-engineering-cosmic-quality",
        icon = ICON_PATH .. "quality-dimensional-engineering-cosmic.png",
        icon_size = ICON_SIZE,
        effects = {
            {
                type = "unlock-quality",
                quality = "dimensional-engineering-cosmic",
            },
        },
        prerequisites = { "dimensional-engineering-divine-quality" },
        unit = {
            count = 30000,
            ingredients = table.deepcopy(promethiumScienceIngredients),
            time = 60,
        },
    },
    {
        type = "technology",
        name = "dimensional-engineering-eternal-quality",
        icon = ICON_PATH .. "quality-dimensional-engineering-eternal.png",
        icon_size = ICON_SIZE,
        effects = {
            {
                type = "unlock-quality",
                quality = "dimensional-engineering-eternal",
            },
        },
        prerequisites = { "dimensional-engineering-cosmic-quality" },
        unit = {
            count = 35000,
            ingredients = table.deepcopy(promethiumScienceIngredients),
            time = 60,
        },
    },
})

if hasYetersDiscovery then
    appendPrerequisite(data.raw["technology"]["dimensional-engineering-mythic-quality"], "dimensional-engineering-yeters-discovery")
end