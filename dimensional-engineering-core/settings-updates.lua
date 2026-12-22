data:extend(
    {
        {
            type = "int-setting",
            name = "dimensional-engineering-change-inventory",
            order = "aa",
            setting_type = "startup",
            default_value = 80,
            minimum_value = 1,
            maximum_value = 1000
        },
        {
            type = "int-setting",
            name = "dimensional-engineering-change-stack",
            order = "ab",
            setting_type = "startup",
            default_value = 1,
            minimum_value = 1,
            maximum_value = 1000
        },
        {
            type = "int-setting",
            name = "dimensional-engineering-long-reach",
            order = "ba",
            setting_type = "startup",
            default_value = 10,
            minimum_value = 1,
            maximum_value = 1000
        },
        {
            type = "int-setting",
            name = "dimensional-engineering-long-mine",
            order = "bb",
            setting_type = "startup",
            default_value = 6,
            minimum_value = 1,
            maximum_value = 1000
        },
        {
            type = "double-setting",
            name = "dimensional-engineering-mining-speed",
            order = "bc",
            setting_type = "startup",
            default_value = 1,
            minimum_value = 0.01,
            maximum_value = 1000
        },
        {
            type = "int-setting",
            name = "dimensional-engineering-light-radius",
            order = "bd",
            setting_type = "startup",
            default_value = 25,
            minimum_value = 1,
            maximum_value = 1000
        },
        {
            type = "bool-setting",
            name = "dimensional-engineering-ores",
            order = "be",
            setting_type = "startup",
            default_value = false,
            per_user = false
        },
        {
            type = "bool-setting",
            name = "dimensional-engineering-yield",
            order = "bf",
            setting_type = "startup",
            default_value = false,
            per_user = false
        },
        {
            type = "bool-setting",
            name = "dimensional-engineering-tree",
            order = "caa",
            setting_type = "startup",
            default_value = false,
            per_user = false
        },
        {
            type = "string-setting",
            name = "dimensional-engineering-item-start",
            order = "cb",
            setting_type = "startup",
            default_value = "Nothing",
            allowed_values = {"Nothing", "Small amount", "Medium amount", "Big amount", "Huge amount"}
        },
        {
            type = "string-setting",
            name = "dimensional-engineering-equip-start",
            order = "cc",
            setting_type = "startup",
            default_value = "Nothing",
            allowed_values = {"Nothing", "Modular armor", "Power armor", "Power armor MK2"}
        },
        {
            type = "bool-setting",
            name = "dimensional-engineering-train-tech",
            order = "cd",
            setting_type = "startup",
            default_value = false,
            per_user = false
        },
        {
            type = "bool-setting",
            name = "dimensional-engineering-robot-tech",
            order = "ce",
            setting_type = "startup",
            default_value = false,
            per_user = false
        },
        {
            type = "int-setting",
            name = "dimensional-engineering-hp",
            order = "da",
            setting_type = "startup",
            default_value = 250,
            minimum_value = 1,
            maximum_value = 100000
        },
        {
            type = "double-setting",
            name = "dimensional-engineering-healing",
            order = "db",
            setting_type = "startup",
            default_value = 0.15,
            minimum_value = 0.1,
            maximum_value = 1000
        },
        {
            type = "bool-setting",
            name = "dimensional-engineering-stack-artillery-bullets",
            order = "cab",
            setting_type = "startup",
            default_value = false,
            per_user = false
        }
    }
)
if not mods["Rampant"] then
    data:extend(
        {
            {
                type = "double-setting",
                name = "dimensional-engineering-bicho-spawner-hp",
                order = "dc",
                setting_type = "startup",
                default_value = 1,
                minimum_value = 0.01,
                maximum_value = 1000
            },
            {
                type = "double-setting",
                name = "dimensional-engineering-bicho-hp",
                order = "dd",
                setting_type = "startup",
                default_value = 1,
                minimum_value = 0.01,
                maximum_value = 1000
            },
            {
                type = "double-setting",
                name = "dimensional-engineering-bicho-healing",
                order = "de",
                setting_type = "startup",
                default_value = 1,
                minimum_value = 0.001,
                maximum_value = 1000
            }
        }
    )
end

if mods["dimensional-engineering-battlefield"] then
    data:extend(
        {
            {
                type = "bool-setting",
                name = "dimensional-engineering-special-turrets",
                order = "cac",
                setting_type = "startup",
                default_value = false,
                per_user = false
            },
            {
                type = "bool-setting",
                name = "dimensional-engineering-special-mines",
                order = "cad",
                setting_type = "startup",
                default_value = false,
                per_user = false
            }
        }
    )
end

if mods["dimensional-engineering-infinite-research"] then
    --order e for infinite research
    data:extend(
        {
            {
                type = "bool-setting",
                name = "dimensional-engineering-storage",
                order = "ec",
                setting_type = "startup",
                default_value = true,
                per_user = false
            },
            {
                type = "bool-setting",
                name = "dimensional-engineering-stack",
                order = "ed",
                setting_type = "startup",
                default_value = true,
                per_user = false
            },
            {
                type = "bool-setting",
                name = "dimensional-engineering-speed",
                order = "ee",
                setting_type = "startup",
                default_value = true,
                per_user = false
            },
            {
                type = "bool-setting",
                name = "dimensional-engineering-speed-gun-turret",
                order = "ef",
                setting_type = "startup",
                default_value = true,
                per_user = false
            },
            {
                type = "bool-setting",
                name = "dimensional-engineering-braking",
                order = "eg",
                setting_type = "startup",
                default_value = true,
                per_user = false
            }
        }
    )
end

if mods["dimensional-engineering-transport"] and mods["dimensional-engineering-equipment"] then
    --order z for misc
    data:extend(
        {
            {
                type = "bool-setting",
                name = "dimensional-engineering-grid",
                order = "za",
                setting_type = "startup",
                default_value = true,
                per_user = false
            },
            {
                type = "bool-setting",
                name = "dimensional-engineering-grid-override",
                order = "zb",
                setting_type = "startup",
                default_value = false,
                per_user = false
            }
        }
    )
end
