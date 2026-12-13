local groupIcons = require("prototypes.item-group-icons")

data:extend(
    {
        {
            type = "item-group",
            name = "trains",
            order = "gg",
            icons = groupIcons("locomotive", "cargo-wagon", "rail-signal")
        },
        {
            type = "item-subgroup",
            name = "trains-rails",
            group = "trains",
            order = "a"
        },
        {
            type = "item-subgroup",
            name = "trains-locomotive",
            group = "trains",
            order = "b"
        },
        {
            type = "item-subgroup",
            name = "trains-wagons",
            group = "trains",
            order = "c"
        },
        {
            type = "item-subgroup",
            name = "trains-liquids",
            group = "trains",
            order = "d"
        },
        {
            type = "item-subgroup",
            name = "trains-artillery",
            group = "trains",
            order = "e"
        },
        {
            type = "item-subgroup",
            name = "trains-misc",
            group = "trains",
            order = "z"
        }
    }
)
