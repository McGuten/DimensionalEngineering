-- =============================================================================
-- dimensional-engineering-enemies Settings
-- =============================================================================
-- All enemy-related settings are defined here for better organization
-- =============================================================================

data:extend({
    -- =========================================================================
    -- BITER TYPES
    -- =========================================================================
    {
        type = "bool-setting",
        name = "dimensional-engineering-laser-biter",
        order = "a-aa",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-physical-biter",
        order = "a-ab",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-impact-biter",
        order = "a-ac",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },

    -- =========================================================================
    -- SPITTER TYPES
    -- =========================================================================
    {
        type = "bool-setting",
        name = "dimensional-engineering-fire-spitter",
        order = "b-aa",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-rocket-spitter",
        order = "b-ab",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-suicide",
        order = "b-ac",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-laser-spitter",
        order = "b-ad",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-physical-spitter",
        order = "b-ae",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-poison-spitter",
        order = "b-af",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-electric-spitter",
        order = "b-ag",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-broodmother-biter",
        order = "a-af",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-broodmother-spitter",
        order = "b-ah",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-swarm-biter",
        order = "a-ai",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-regenerator-biter",
        order = "a-aj",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-regenerator-spitter",
        order = "b-ak",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-berserker-biter",
        order = "a-al",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-tank-biter",
        order = "a-am",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-tank-spitter",
        order = "b-al",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-tank-worm",
        order = "c-ab",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },

    -- =========================================================================
    -- WORMS
    -- =========================================================================
    {
        type = "bool-setting",
        name = "dimensional-engineering-worm",
        order = "c-aa",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },

    -- =========================================================================
    -- BOSS (Tier 11 - Super powerful enemies)
    -- =========================================================================
    {
        type = "bool-setting",
        name = "dimensional-engineering-boss",
        order = "z-aa",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },

    -- =========================================================================
    -- DEATH EFFECTS CONFIGURATION
    -- =========================================================================
    {
        type = "bool-setting",
        name = "dimensional-engineering-death-effects",
        order = "d-aa",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "double-setting",
        name = "dimensional-engineering-death-effect-scale",
        order = "d-ab",
        setting_type = "startup",
        default_value = 1.0,
        minimum_value = 0.25,
        maximum_value = 3.0,
        per_user = false
    },

    -- =========================================================================
    -- SPECIAL ATTACKS CONFIGURATION
    -- =========================================================================
    {
        type = "bool-setting",
        name = "dimensional-engineering-typed-damage",
        order = "e-aa",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },
    {
        type = "bool-setting",
        name = "dimensional-engineering-attack-stickers",
        order = "e-ab",
        setting_type = "startup",
        default_value = true,
        per_user = false
    },

    -- =========================================================================
    -- DIFFICULTY SCALING
    -- =========================================================================
    {
        type = "double-setting",
        name = "dimensional-engineering-health-multiplier",
        order = "f-aa",
        setting_type = "startup",
        default_value = 1.0,
        minimum_value = 0.25,
        maximum_value = 5.0,
        per_user = false
    },
    {
        type = "double-setting",
        name = "dimensional-engineering-damage-multiplier",
        order = "f-ab",
        setting_type = "startup",
        default_value = 1.0,
        minimum_value = 0.25,
        maximum_value = 5.0,
        per_user = false
    },
    {
        type = "double-setting",
        name = "dimensional-engineering-speed-multiplier",
        order = "f-ac",
        setting_type = "startup",
        default_value = 1.0,
        minimum_value = 0.5,
        maximum_value = 2.0,
        per_user = false
    }
})

-- =============================================================================
-- SPACE AGE EXCLUSIVE TYPES (Railgun)
-- =============================================================================
-- These enemy types only appear when Space Age DLC is installed

if mods["space-age"] then
    data:extend({
        -- Railgun Biter (high-velocity physical damage, armor piercing)
        {
            type = "bool-setting",
            name = "dimensional-engineering-railgun-biter",
            order = "a-sa-a",
            setting_type = "startup",
            default_value = true,
            per_user = false
        },
        -- Railgun Spitter (shoots railgun beam)
        {
            type = "bool-setting",
            name = "dimensional-engineering-railgun-spitter",
            order = "b-sa-a",
            setting_type = "startup",
            default_value = true,
            per_user = false
        },
        -- Railgun Worm
        {
            type = "bool-setting",
            name = "dimensional-engineering-railgun-worm",
            order = "c-sa-a",
            setting_type = "startup",
            default_value = true,
            per_user = false
        }
    })
end