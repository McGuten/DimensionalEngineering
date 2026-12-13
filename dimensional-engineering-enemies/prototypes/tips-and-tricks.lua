-- =============================================================================
-- dimensional-engineering-enemies - Tips and Tricks
-- =============================================================================
-- Provides in-game documentation about enemy types and mechanics.
-- Part of the larger Dimensional Engineering Tips and Tricks category.
-- =============================================================================

local simulations = require("prototypes.tips-and-tricks-simulations")

data:extend({
    -- =============================================================================
    -- MAIN CATEGORY: Dimensional Engineering Mod
    -- =============================================================================
    {
        type = "tips-and-tricks-item-category",
        name = "dimensional-engineering",
        order = "z-[dimensional-engineering]"  -- At the end of the list
    },

    -- =============================================================================
    -- DIMENSIONAL ENGINEERING ENEMIES - MAIN ENTRY
    -- =============================================================================
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-intro",
        tag = "[entity=biter-spawner]",
        category = "dimensional-engineering",
        order = "a",
        is_title = true,
        starting_status = "unlocked",
        simulation = simulations.enemies_intro
    },

    -- =============================================================================
    -- TIER SYSTEM EXPLANATION
    -- =============================================================================
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-tiers",
        tag = "[img=utility/danger_icon]",
        category = "dimensional-engineering",
        order = "a-a",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.tier_system
    },

    -- =============================================================================
    -- FULL BATTLE - All enemies combined
    -- =============================================================================
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-full-battle",
        tag = "[item=submachine-gun]",
        category = "dimensional-engineering",
        order = "a-b",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.full_battle
    },

    -- =============================================================================
    -- ENEMY TYPES - BITERS
    -- =============================================================================
    
    -- Normal Biters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-normal-biter",
        tag = "[entity=medium-biter]",
        category = "dimensional-engineering",
        order = "b-a",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.normal_biter
    },

    -- Laser Biters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-laser-biter",
        tag = "[item=laser-turret]",
        category = "dimensional-engineering",
        order = "b-b",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.laser_biter
    },

    -- Physical/Armored Biters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-physical-biter",
        tag = "[item=piercing-rounds-magazine]",
        category = "dimensional-engineering",
        order = "b-c",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.physical_biter
    },

    -- Impact Biters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-impact-biter",
        tag = "[item=tank]",
        category = "dimensional-engineering",
        order = "b-d",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.impact_biter
    },

    -- Broodmother Biters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-broodmother-biter",
        tag = "[entity=biter-spawner]",
        category = "dimensional-engineering",
        order = "b-e",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.broodmother_biter
    },

    -- Swarm Biters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-swarm-biter",
        tag = "[entity=small-biter]",
        category = "dimensional-engineering",
        order = "b-f",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.swarm_biter
    },

    -- Regenerator Biters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-regenerator-biter",
        tag = "[item=repair-pack]",
        category = "dimensional-engineering",
        order = "b-g",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.regenerator_biter
    },

    -- Berserker Biters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-berserker-biter",
        tag = "[item=grenade]",
        category = "dimensional-engineering",
        order = "b-h",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.berserker_biter
    },

    -- Tank Enemies (biters, spitters, worms)
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-tank",
        tag = "[item=heavy-armor]",
        category = "dimensional-engineering",
        order = "b-i",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.tank_enemy
    },

    -- =============================================================================
    -- ENEMY TYPES - SPITTERS
    -- =============================================================================

    -- Fire Spitters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-fire-spitter",
        tag = "[item=flamethrower-turret]",
        category = "dimensional-engineering",
        order = "c-a",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.fire_spitter
    },

    -- Rocket Spitters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-rocket-spitter",
        tag = "[item=rocket-launcher]",
        category = "dimensional-engineering",
        order = "c-b",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.rocket_spitter
    },

    -- Suicide Spitters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-suicide-spitter",
        tag = "[item=explosive-rocket]",
        category = "dimensional-engineering",
        order = "c-c",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.suicide_spitter
    },

    -- Poison Spitters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-poison-spitter",
        tag = "[item=poison-capsule]",
        category = "dimensional-engineering",
        order = "c-d",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.poison_spitter
    },

    -- Electric Spitters
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-electric-spitter",
        tag = "[item=battery]",
        category = "dimensional-engineering",
        order = "c-e",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.electric_spitter
    },

    -- =============================================================================
    -- SPACE AGE ENEMIES (only if Space Age is active)
    -- =============================================================================
    
    -- Railgun enemies entry (appears if mod has SA dependency)
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-railgun",
        tag = "[item=railgun]",
        category = "dimensional-engineering",
        order = "d-a",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.railgun_enemies
    },

    -- =============================================================================
    -- BOSS ENEMIES
    -- =============================================================================
    {
        type = "tips-and-tricks-item",
        name = "dimensional-engineering-enemies-bosses",
        tag = "[entity=behemoth-biter]",
        category = "dimensional-engineering",
        order = "e",
        indent = 1,
        starting_status = "unlocked",
        simulation = simulations.boss_enemy
    }
})
