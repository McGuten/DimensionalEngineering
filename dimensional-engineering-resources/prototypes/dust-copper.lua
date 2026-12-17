local DustCommon = require("prototypes.dust-common")

data:extend({
    {
        type = "item",
        name = "dimensional-engineering-copper-dust",
        icons = DustCommon.make_dust_pile_icons(DustCommon.tints.copper),
        subgroup = "plates-dust",
        order = "b",
        stack_size = 200
    },
    {
        type = "recipe",
        auto_recycle = false,
        name = "dimensional-engineering-copper-plate",
        icon = "__base__/graphics/icons/copper-plate.png",
        icon_size = 64,
        subgroup = "plates-plates2",
        order = "b",
        categories = { "smelting" },
        energy_required = 3.2,
        allow_productivity = true,
        ingredients = {
            { type = "item", name = "dimensional-engineering-copper-dust", amount = 1 }
        },
        results = {
            { type = "item", name = "copper-plate", amount = 1 }
        }
    },
    {
        type = "recipe",
        auto_recycle = false,
        name = "dimensional-engineering-copper-dust",
        enabled = false,
        categories = { "mashering" },
        energy_required = 3.2,
        allow_productivity = true,
        icons = DustCommon.make_dust_pile_icons(DustCommon.tints.copper),
        ingredients = {
            { type = "item", name = "copper-ore", amount = 1 }
        },
        results = {
            { type = "item", name = "dimensional-engineering-copper-dust", amount = 2 }
        }
    }
})
