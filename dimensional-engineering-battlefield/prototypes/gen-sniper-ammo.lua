-------------------------------------------------------------------------------
-- Dimensional Engineering Battlefield - Sniper Ammo
-- Shared sniper ammunition for the manual rifle and sniper gun turrets
-------------------------------------------------------------------------------

local CostConfig = require("__dimensional-engineering-core__.lib.costs.config")

local sniperRoundsCategoryIcon = "__dimensional-engineering-battlefield__/graphics/icon/sniper/sniper-magazine.png"
local sniperMagazineItemIcon = "__dimensional-engineering-battlefield__/graphics/icon/sniper/sniper-magazine.png"
local sniperMagazineTechIcon = "__dimensional-engineering-battlefield__/graphics/icon/sniper/sniper-magazine-tech.png"
local piercingSniperMagazineItemIcon = "__dimensional-engineering-battlefield__/graphics/icon/sniper/piercing-sniper-magazine.png"
local piercingSniperMagazineTechIcon = "__dimensional-engineering-battlefield__/graphics/icon/sniper/piercing-sniper-magazine-tech.png"
local uraniumSniperMagazineItemIcon = "__dimensional-engineering-battlefield__/graphics/icon/sniper/uranium-sniper-magazine.png"
local uraniumSniperMagazineTechIcon = "__dimensional-engineering-battlefield__/graphics/icon/sniper/uranium-sniper-magazine-tech.png"
local tungstenSniperMagazineItemIcon = "__dimensional-engineering-battlefield__/graphics/icon/sniper/tungsten-sniper-magazine.png"
local tungstenSniperMagazineTechIcon = "__dimensional-engineering-battlefield__/graphics/icon/sniper/tungsten-sniper-magazine-tech.png"
local uraniumTungstenSniperMagazineItemIcon = "__dimensional-engineering-battlefield__/graphics/icon/sniper/uranium-tungsten-sniper-magazine.png"
local uraniumTungstenSniperMagazineTechIcon = "__dimensional-engineering-battlefield__/graphics/icon/sniper/uranium-tungsten-sniper-magazine-tech.png"

local sniperMagazineDamage = 10
local piercingSniperMagazineDamage = 16
local tungstenSniperMagazineDamage = 20
local uraniumSniperMagazineDamage = 24
local uraniumTungstenSniperMagazineDamage = 32

local function ammo_effects(damage)
    return {
        action = {
            type = "direct",
            action_delivery = {
                type = "instant",
                source_effects = {
                    {
                        type = "create-explosion",
                        entity_name = "explosion-gunshot",
                        only_when_visible = true
                    }
                },
                target_effects = {
                    {
                        type = "create-entity",
                        entity_name = "explosion-hit",
                        offsets = { { 0, 1 } },
                        offset_deviation = { { -0.5, -0.5 }, { 0.5, 0.5 } },
                        only_when_visible = true
                    },
                    {
                        type = "damage",
                        damage = { amount = damage, type = "physical" }
                    },
                    {
                        type = "activate-impact",
                        deliver_category = "bullet"
                    }
                }
            }
        }
    }
end

data:extend({
    {
        type = "ammo-category",
        name = "dimensional-engineering-sniper-rounds",
        icon = sniperRoundsCategoryIcon,
        icon_size = 64,
        subgroup = "ammo-category"
    },
    {
        type = "ammo",
        name = "dimensional-engineering-sniper-magazine",
        icon = sniperMagazineItemIcon,
        icon_size = 64,
        ammo_category = "dimensional-engineering-sniper-rounds",
        ammo_type = ammo_effects(sniperMagazineDamage),
        magazine_size = 5,
        subgroup = "equipment-sniper",
        order = "b",
        stack_size = 100
    },
    {
        type = "ammo",
        name = "dimensional-engineering-piercing-sniper-magazine",
        icon = piercingSniperMagazineItemIcon,
        icon_size = 64,
        ammo_category = "dimensional-engineering-sniper-rounds",
        ammo_type = ammo_effects(piercingSniperMagazineDamage),
        magazine_size = 5,
        subgroup = "equipment-sniper",
        order = "c",
        stack_size = 100
    },
    {
        type = "ammo",
        name = "dimensional-engineering-uranium-sniper-magazine",
        icon = uraniumSniperMagazineItemIcon,
        icon_size = 64,
        ammo_category = "dimensional-engineering-sniper-rounds",
        ammo_type = ammo_effects(uraniumSniperMagazineDamage),
        magazine_size = 5,
        subgroup = "equipment-sniper",
        order = "e",
        stack_size = 100
    },
    {
        type = "recipe",
        name = "dimensional-engineering-sniper-magazine",
        enabled = false,
        energy_required = 2,
        subgroup = "equipment-sniper",
        order = "b",
        ingredients = {
            { type = "item", name = "firearm-magazine", amount = 1 },
            { type = "item", name = "steel-plate", amount = 1 },
            { type = "item", name = "copper-plate", amount = 2 }
        },
        results = { { type = "item", name = "dimensional-engineering-sniper-magazine", amount = 1 } },
        icon = sniperMagazineItemIcon,
        icon_size = 64
    },
    {
        type = "recipe",
        name = "dimensional-engineering-piercing-sniper-magazine",
        enabled = false,
        energy_required = 3,
        subgroup = "equipment-sniper",
        order = "c",
        ingredients = {
            { type = "item", name = "dimensional-engineering-sniper-magazine", amount = 1 },
            { type = "item", name = "steel-plate", amount = 2 },
            { type = "item", name = "copper-plate", amount = 2 }
        },
        results = { { type = "item", name = "dimensional-engineering-piercing-sniper-magazine", amount = 1 } },
        icon = piercingSniperMagazineItemIcon,
        icon_size = 64
    },
    {
        type = "recipe",
        name = "dimensional-engineering-uranium-sniper-magazine",
        enabled = false,
        energy_required = 10,
        subgroup = "equipment-sniper",
        order = "e",
        ingredients = {
            { type = "item", name = "dimensional-engineering-piercing-sniper-magazine", amount = 1 },
            { type = "item", name = "uranium-238", amount = 1 }
        },
        results = { { type = "item", name = "dimensional-engineering-uranium-sniper-magazine", amount = 1 } },
        icon = uraniumSniperMagazineItemIcon,
        icon_size = 64
    },
    {
        type = "technology",
        name = "dimensional-engineering-piercing-sniper-rounds",
        icon = piercingSniperMagazineTechIcon,
        icon_size = 256,
        effects = {
            {
                type = "unlock-recipe",
                recipe = "dimensional-engineering-piercing-sniper-magazine"
            }
        },
        prerequisites = { "dimensional-engineering-gun-turret-sniper-1", "physical-projectile-damage-3" },
        unit = {
            count = 150,
            ingredients = {
                { "automation-science-pack", 1 },
                { "logistic-science-pack", 1 },
                { "military-science-pack", 1 }
            },
            time = 30
        },
        order = "e-a-b"
    },
    {
        type = "technology",
        name = "dimensional-engineering-uranium-sniper-rounds",
        icon = uraniumSniperMagazineTechIcon,
        icon_size = 256,
        effects = {
            {
                type = "unlock-recipe",
                recipe = "dimensional-engineering-uranium-sniper-magazine"
            }
        },
        prerequisites = { "dimensional-engineering-piercing-sniper-rounds", "uranium-ammo" },
        unit = {
            count = 400,
            ingredients = {
                { "automation-science-pack", 1 },
                { "logistic-science-pack", 1 },
                { "chemical-science-pack", 1 },
                { "military-science-pack", 1 },
                { "utility-science-pack", 1 }
            },
            time = 45
        },
        order = "e-a-d"
    }
})

if CostConfig.shouldUseSpaceAgeMaterials() then
    data:extend({
        {
            type = "ammo",
            name = "dimensional-engineering-tungsten-sniper-magazine",
            icon = tungstenSniperMagazineItemIcon,
            icon_size = 64,
            ammo_category = "dimensional-engineering-sniper-rounds",
            ammo_type = ammo_effects(tungstenSniperMagazineDamage),
            magazine_size = 5,
            subgroup = "equipment-sniper",
            order = "d",
            stack_size = 100
        },
        {
            type = "ammo",
            name = "dimensional-engineering-uranium-tungsten-sniper-magazine",
            icon = uraniumTungstenSniperMagazineItemIcon,
            icon_size = 64,
            ammo_category = "dimensional-engineering-sniper-rounds",
            ammo_type = ammo_effects(uraniumTungstenSniperMagazineDamage),
            magazine_size = 5,
            subgroup = "equipment-sniper",
            order = "f",
            stack_size = 100
        },
        {
            type = "recipe",
            name = "dimensional-engineering-tungsten-sniper-magazine",
            enabled = false,
            energy_required = 8,
            subgroup = "equipment-sniper",
            order = "d",
            ingredients = {
                { type = "item", name = "dimensional-engineering-piercing-sniper-magazine", amount = 1 },
                { type = "item", name = "tungsten-plate", amount = 1 }
            },
            results = { { type = "item", name = "dimensional-engineering-tungsten-sniper-magazine", amount = 1 } },
            icon = tungstenSniperMagazineItemIcon,
            icon_size = 64
        },
        {
            type = "recipe",
            name = "dimensional-engineering-uranium-tungsten-sniper-magazine",
            enabled = false,
            energy_required = 12,
            subgroup = "equipment-sniper",
            order = "f",
            ingredients = {
                { type = "item", name = "dimensional-engineering-uranium-sniper-magazine", amount = 1 },
                { type = "item", name = "tungsten-plate", amount = 1 }
            },
            results = { { type = "item", name = "dimensional-engineering-uranium-tungsten-sniper-magazine", amount = 1 } },
            icon = uraniumTungstenSniperMagazineItemIcon,
            icon_size = 64
        },
        {
            type = "technology",
            name = "dimensional-engineering-tungsten-sniper-rounds",
            icon = tungstenSniperMagazineTechIcon,
            icon_size = 256,
            effects = {
                {
                    type = "unlock-recipe",
                    recipe = "dimensional-engineering-tungsten-sniper-magazine"
                }
            },
            prerequisites = { "dimensional-engineering-piercing-sniper-rounds", "space-science-pack", "metallurgic-science-pack" },
            unit = {
                count = 600,
                ingredients = {
                    { "automation-science-pack", 1 },
                    { "logistic-science-pack", 1 },
                    { "chemical-science-pack", 1 },
                    { "military-science-pack", 1 },
                    { "utility-science-pack", 1 },
                    { "space-science-pack", 1 },
                    { "metallurgic-science-pack", 1 }
                },
                time = 45
            },
            order = "e-a-c"
        },
        {
            type = "technology",
            name = "dimensional-engineering-uranium-tungsten-sniper-rounds",
            icon = uraniumTungstenSniperMagazineTechIcon,
            icon_size = 256,
            effects = {
                {
                    type = "unlock-recipe",
                    recipe = "dimensional-engineering-uranium-tungsten-sniper-magazine"
                }
            },
            prerequisites = { "dimensional-engineering-tungsten-sniper-rounds", "dimensional-engineering-uranium-sniper-rounds" },
            unit = {
                count = 900,
                ingredients = {
                    { "automation-science-pack", 1 },
                    { "logistic-science-pack", 1 },
                    { "chemical-science-pack", 1 },
                    { "military-science-pack", 1 },
                    { "utility-science-pack", 1 },
                    { "space-science-pack", 1 },
                    { "metallurgic-science-pack", 1 }
                },
                time = 60
            },
            order = "e-a-e"
        }
    })
end