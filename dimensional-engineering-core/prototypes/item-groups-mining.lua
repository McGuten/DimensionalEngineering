local groupIcons = require("prototypes.item-group-icons")

data:extend(
    {
        {
            type = "item-group",
            name = "mining",
            order = "ga",
            icons = groupIcons("assembling-machine-3", "electric-mining-drill", "electric-furnace")
        },
        {
            type = "item-subgroup",
            name = "pick",
            group = "mining",
            order = "aa"
        },
        {
            type = "item-subgroup",
            name = "repair",
            group = "mining",
            order = "ab"
        },
        {
            type = "item-subgroup",
            name = "store-solid",
            group = "mining",
            order = "ba"
        },
        {
            type = "item-subgroup",
            name = "store-steel-chest",
            group = "mining",
            order = "bb"
        },
        {
            type = "item-subgroup",
            name = "mining-range",
            group = "mining",
            order = "bc"
        },
        {
            type = "item-subgroup",
            name = "mining-speed",
            group = "mining",
            order = "ca"
        },
        {
            type = "item-subgroup",
            name = "furnace-coal",
            group = "mining",
            order = "d"
        },
        {
            type = "item-subgroup",
            name = "furnace-electric",
            group = "mining",
            order = "e"
        },
        {
            type = "item-subgroup",
            name = "masher",
            group = "mining",
            order = "f"
        },
        {
            type = "item-subgroup",
            name = "furnace-industrial",
            group = "mining",
            order = "g"
        },
        {
            type = "item-subgroup",
            name = "assembling-machine",
            group = "mining",
            order = "h"
        },
        {
            type = "item-subgroup",
            name = "lab",
            group = "mining",
            order = "i"
        },
        {
            type = "item-subgroup",
            name = "biolab",
            group = "mining",
            order = "j"
        },
        {
            type = "item-subgroup",
            name = "mining-recycler",
            group = "mining",
            order = "k"
        },
    }
)
