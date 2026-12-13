local groupIcons = require("prototypes.item-group-icons")

data:extend(
    {
        {
            type = "item-group",
            name = "nuclear",
            order = "gh",
            icons = groupIcons("nuclear-reactor", "uranium-fuel-cell", "steam-turbine")
        },
        {
            type = "item-subgroup",
            name = "nuclear-centri",
            group = "nuclear",
            order = "a"
        },
        {
            type = "item-subgroup",
            name = "nuclear-reactor",
            group = "nuclear",
            order = "b"
        },
        {
            type = "item-subgroup",
            name = "nuclear-turbine",
            group = "nuclear",
            order = "c"
        },
        {
            type = "item-subgroup",
            name = "nuclear-heat",
            group = "nuclear",
            order = "d"
        },
        {
            type = "item-subgroup",
            name = "nuclear-pipe",
            group = "nuclear",
            order = "e"
        },
        {
            type = "item-subgroup",
            name = "nuclear-recipe",
            group = "nuclear",
            order = "y"
        },
        {
            type = "item-subgroup",
            name = "nuclear-item",
            group = "nuclear",
            order = "z"
        }
    }
)
