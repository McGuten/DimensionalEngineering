data:extend(
    {
        {
            type = "technology",
            name = "dimensional-engineering-crafting-speed-1",
            icon = "__dimensional-engineering-infinite-research__/graphics/icon/crafting-speed.png",
            icon_size = 128,
            effects = {
                {
                    type = "character-crafting-speed",
                    modifier = 1
                }
            },
            unit = {
                count_formula = "20*(L)",
                ingredients = {
                    {"automation-science-pack", 1}
                },
                time = 10
            },
            upgrade = true,
            max_level = 5,
            order = "b-f-h"
        },
        {
            type = "technology",
            name = "dimensional-engineering-crafting-speed-6",
            icon = "__dimensional-engineering-infinite-research__/graphics/icon/crafting-speed.png",
            icon_size = 128,
            effects = {
                {
                    type = "character-crafting-speed",
                    modifier = 1
                }
            },
            prerequisites = {"dimensional-engineering-crafting-speed-1"},
            unit = {
                count_formula = "20*(L)",
                ingredients = {
                    {"automation-science-pack", 1},
                    {"logistic-science-pack", 1}
                },
                time = 10
            },
            upgrade = true,
            max_level = 10,
            order = "b-f-h"
        },
        {
            type = "technology",
            name = "dimensional-engineering-crafting-speed-11",
            icon = "__dimensional-engineering-infinite-research__/graphics/icon/crafting-speed.png",
            icon_size = 128,
            effects = {
                {
                    type = "character-crafting-speed",
                    modifier = 1
                }
            },
            prerequisites = {"dimensional-engineering-crafting-speed-6"},
            unit = {
                count_formula = "20*(L)",
                ingredients = {
                    {"automation-science-pack", 1},
                    {"logistic-science-pack", 1},
                    {"chemical-science-pack", 1}
                },
                time = 10
            },
            upgrade = true,
            max_level = 15,
            order = "b-f-h"
        },
        {
            type = "technology",
            name = "dimensional-engineering-crafting-speed-16",
            icon = "__dimensional-engineering-infinite-research__/graphics/icon/crafting-speed.png",
            icon_size = 128,
            effects = {
                {
                    type = "character-crafting-speed",
                    modifier = 1
                }
            },
            prerequisites = {"dimensional-engineering-crafting-speed-11"},
            unit = {
                count_formula = "20*(L)",
                ingredients = {
                    {"automation-science-pack", 1},
                    {"logistic-science-pack", 1},
                    {"chemical-science-pack", 1},
                    {"production-science-pack", 1}
                },
                time = 10
            },
            upgrade = true,
            max_level = 20,
            order = "b-f-h"
        },
        {
            type = "technology",
            name = "dimensional-engineering-crafting-speed-21",
            icon = "__dimensional-engineering-infinite-research__/graphics/icon/crafting-speed.png",
            icon_size = 128,
            effects = {
                {
                    type = "character-crafting-speed",
                    modifier = 1
                }
            },
            prerequisites = {"dimensional-engineering-crafting-speed-16"},
            unit = {
                count_formula = "20*(L)",
                ingredients = {
                    {"automation-science-pack", 1},
                    {"logistic-science-pack", 1},
                    {"chemical-science-pack", 1},
                    {"production-science-pack", 1},
                    {"utility-science-pack", 1}
                },
                time = 10
            },
            upgrade = true,
            max_level = 25,
            order = "b-f-h"
        },
        {
            type = "technology",
            name = "dimensional-engineering-crafting-speed-26",
            icon = "__dimensional-engineering-infinite-research__/graphics/icon/crafting-speed.png",
            icon_size = 128,
            effects = {
                {
                    type = "character-crafting-speed",
                    modifier = 1
                }
            },
            prerequisites = {"dimensional-engineering-crafting-speed-21"},
            unit = {
                count_formula = "20*(L)",
                ingredients = {
                    {"automation-science-pack", 1},
                    {"logistic-science-pack", 1},
                    {"chemical-science-pack", 1},
                    {"production-science-pack", 1},
                    {"utility-science-pack", 1},
                    {"space-science-pack", 1}
                },
                time = 10
            },
            max_level = "infinite",
            upgrade = true,
            order = "b-f-h"
        }
    }
)
