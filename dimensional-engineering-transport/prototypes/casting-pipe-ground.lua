-- Foundry casting for the long pipe-to-ground variants, mirroring Space Age's
-- casting-pipe-to-ground: the iron plates become molten iron (50, as vanilla),
-- the pipes stay. Unlocked together with the vanilla one by the foundry tech.
if not mods["space-age"] then
    return
end

local MOLTEN_IRON_ICON = "__space-age__/graphics/icons/fluid/molten-iron.png"

local function castingRecipe(length, order)
    local itemName = "dimensional-engineering-pipe-to-ground-mk1-" .. length
    return {
        type = "recipe",
        name = "dimensional-engineering-casting-pipe-to-ground-mk1-" .. length,
        categories = { "metallurgy" },
        subgroup = "transport-pipe",
        order = order,
        icons = {
            {
                icon = "__dimensional-engineering-transport__/graphics/icon/pipe/icon_dimensional_pipe-to-underground_1_" .. length .. "_.png",
                icon_size = 32
            },
            { icon = MOLTEN_IRON_ICON, icon_size = 64, scale = 0.25, shift = { -8, -8 } }
        },
        enabled = false,
        ingredients = {
            { type = "fluid", name = "molten-iron", amount = 50, fluidbox_multiplier = 10 },
            { type = "item",  name = "pipe",        amount = length }
        },
        energy_required = 1,
        allow_decomposition = false,
        results = {
            { type = "item", name = itemName, amount = 2 }
        },
        allow_productivity = false,
        auto_recycle = false
    }
end

data:extend({
    castingRecipe(30, "e[casting]-c[pipe-ground-30]"),
    castingRecipe(50, "e[casting]-d[pipe-ground-50]")
})

local foundry = data.raw.technology["foundry"]
if foundry and foundry.effects then
    table.insert(foundry.effects, { type = "unlock-recipe", recipe = "dimensional-engineering-casting-pipe-to-ground-mk1-30" })
    table.insert(foundry.effects, { type = "unlock-recipe", recipe = "dimensional-engineering-casting-pipe-to-ground-mk1-50" })
end
