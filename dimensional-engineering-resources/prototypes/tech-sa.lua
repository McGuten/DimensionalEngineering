-------------------------------------------------------------------------------
-- Dimensional Engineering Resources - Space Age planetary techs
-- Four techs (one per planet) unlocking dust-sa.lua recipes.
-------------------------------------------------------------------------------

if not mods["space-age"] then
    return
end

local DustCommon = require("prototypes.dust-common")

data:extend({
    {
        type = "technology",
        name = "dimensional-engineering-vulcanus-resources",
        icons = DustCommon.make_dust_technology_icons(
            "__space-age__/graphics/icons/tungsten-ore.png",
            DustCommon.tints.tungsten,
            "__space-age__/graphics/icons/calcite.png"
        ),
        prerequisites = { "foundry", "tungsten-steel" },
        effects = {
            { type = "unlock-recipe", recipe = "dimensional-engineering-tungsten-dust" },
            { type = "unlock-recipe", recipe = "dimensional-engineering-tungsten-plate" },
            { type = "unlock-recipe", recipe = "dimensional-engineering-calcite-dust" },
            { type = "unlock-recipe", recipe = "dimensional-engineering-molten-iron-from-lava" },
            { type = "unlock-recipe", recipe = "dimensional-engineering-molten-copper-from-lava" }
        },
        unit = {
            count = 500,
            ingredients = {
                { "automation-science-pack", 1 },
                { "logistic-science-pack",   1 },
                { "chemical-science-pack",   1 },
                { "production-science-pack", 1 },
                { "utility-science-pack",    1 },
                { "metallurgic-science-pack", 1 }
            },
            time = 30
        },
        order = "c-c-c"
    },
    {
        type = "technology",
        name = "dimensional-engineering-fulgora-resources",
        icons = DustCommon.make_dust_technology_icons(
            "__space-age__/graphics/icons/holmium-ore.png",
            DustCommon.tints.holmium,
            "__space-age__/graphics/icons/scrap.png"
        ),
        prerequisites = { "recycling", "holmium-processing" },
        effects = {
            { type = "unlock-recipe", recipe = "dimensional-engineering-holmium-dust" },
            { type = "unlock-recipe", recipe = "dimensional-engineering-holmium-solution" },
            { type = "unlock-recipe", recipe = "dimensional-engineering-scrap-compact" },
            { type = "unlock-recipe", recipe = "dimensional-engineering-compacted-scrap-recycling" }
        },
        unit = {
            count = 500,
            ingredients = {
                { "automation-science-pack", 1 },
                { "logistic-science-pack",   1 },
                { "chemical-science-pack",   1 },
                { "production-science-pack", 1 },
                { "utility-science-pack",    1 },
                { "electromagnetic-science-pack", 1 }
            },
            time = 30
        },
        order = "c-c-d"
    },
    {
        type = "technology",
        name = "dimensional-engineering-gleba-resources",
        icons = {
            {
                icon = "__space-age__/graphics/icons/yumako-processing.png",
                icon_size = 64
            },
            {
                icon = "__space-age__/graphics/icons/jellynut-processing.png",
                icon_size = 64,
                scale = 0.45,
                shift = { -12, -12 }
            }
        },
        prerequisites = { "yumako", "jellynut" },
        effects = {
            { type = "unlock-recipe", recipe = "dimensional-engineering-yumako-processing" },
            { type = "unlock-recipe", recipe = "dimensional-engineering-jellynut-processing" }
        },
        unit = {
            count = 500,
            ingredients = {
                { "automation-science-pack", 1 },
                { "logistic-science-pack",   1 },
                { "chemical-science-pack",   1 },
                { "production-science-pack", 1 },
                { "utility-science-pack",    1 },
                { "agricultural-science-pack", 1 }
            },
            time = 30
        },
        order = "c-c-e"
    },
    {
        type = "technology",
        name = "dimensional-engineering-aquilo-resources",
        icon = "__space-age__/graphics/technology/lithium-processing.png",
        icon_size = 256,
        prerequisites = { "lithium-processing", "cryogenic-plant" },
        effects = {
            { type = "unlock-recipe", recipe = "dimensional-engineering-ammoniacal-solution-separation" },
            { type = "unlock-recipe", recipe = "dimensional-engineering-lithium" }
        },
        unit = {
            count = 500,
            ingredients = {
                { "automation-science-pack", 1 },
                { "logistic-science-pack",   1 },
                { "chemical-science-pack",   1 },
                { "production-science-pack", 1 },
                { "utility-science-pack",    1 },
                { "cryogenic-science-pack",  1 }
            },
            time = 30
        },
        order = "c-c-f"
    }
})
