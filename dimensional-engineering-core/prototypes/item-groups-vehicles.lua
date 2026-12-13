local groupIcons = require("prototypes.item-group-icons")

data:extend(
    {
        {
            type = "item-group",
            name = "vehicles",
            order = "gy",
            icons = groupIcons("tank", "car", "spidertron")
        },
        {
            type = "item-subgroup",
            name = "vehicles-car",
            group = "vehicles",
            order = "1"
        },
        {
            type = "item-subgroup",
            name = "vehicles-truck",
            group = "vehicles",
            order = "2"
        },
        {
            type = "item-subgroup",
            name = "vehicles-air",
            group = "vehicles",
            order = "3"
        },
        {
            type = "item-subgroup",
            name = "vehicles-boat",
            group = "vehicles",
            order = "4"
        },
        {
            type = "item-subgroup",
            name = "vehicles-tank",
            group = "vehicles",
            order = "5"
        },
        {
            type = "item-subgroup",
            name = "vehicles-spider",
            group = "vehicles",
            order = "6"
        },
        {
            type = "item-subgroup",
            name = "vehicles-arty",
            group = "vehicles",
            order = "7"
        }
    }
)
