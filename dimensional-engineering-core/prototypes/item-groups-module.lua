local groupIcons = require("prototypes.item-group-icons")

data:extend(
    {
        {
            type = "item-group",
            name = "module",
            order = "gf",
            icons = groupIcons("beacon", "speed-module", "productivity-module")
        },
        {
            type = "item-subgroup",
            name = "speed",
            group = "module",
            order = "a"
        },
        {
            type = "item-subgroup",
            name = "efficiency",
            group = "module",
            order = "b"
        },
        {
            type = "item-subgroup",
            name = "productivity",
            group = "module",
            order = "c"
        },
        {
            type = "item-subgroup",
            name = "quality",
            group = "module",
            order = "d"
        },
        {
            type = "item-subgroup",
            name = "pollution",
            group = "module",
            order = "h"
        },
        {
            type = "item-subgroup",
            name = "merged",
            group = "module",
            order = "f"
        },
        {
            type = "item-subgroup",
            name = "beacon",
            group = "module",
            order = "g"
        },
    }
)
