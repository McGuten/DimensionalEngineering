local runtimeFamilies = {
    {
        id = "artillery",
        draw_runtime_tier = true,
        type_filters = { "artillery-turret", "artillery-wagon" },
        base_names = {
            ["artillery-turret"] = 1,
            ["artillery-wagon"] = 1
        },
        patterns = {
            "^dimensional%-engineering%-artillery%-turret%-(%d+)$",
            "^dimensional%-engineering%-artillery%-wagon%-(%d+)$"
        }
    },
    {
        id = "storage",
        draw_runtime_tier = true,
        required_mods = { "dimensional-engineering-storage" },
        type_filters = { "container", "logistic-container" },
        base_names = {
            ["steel-chest"] = 1,
            ["passive-provider-chest"] = 1,
            ["active-provider-chest"] = 1,
            ["storage-chest"] = 1,
            ["buffer-chest"] = 1,
            ["requester-chest"] = 1
        },
        patterns = {
            "^dimensional%-engineering%-steel%-chest%-(%d+)$",
            "^dimensional%-engineering%-passive%-provider%-chest%-(%d+)$",
            "^dimensional%-engineering%-active%-provider%-chest%-(%d+)$",
            "^dimensional%-engineering%-storage%-chest%-(%d+)$",
            "^dimensional%-engineering%-buffer%-chest%-(%d+)$",
            "^dimensional%-engineering%-requester%-chest%-(%d+)$"
        }
    },
    {
        id = "battlefield",
        draw_runtime_tier = true,
        required_mods = { "dimensional-engineering-battlefield" },
        type_filters = { "ammo-turret", "electric-turret", "land-mine" },
        base_names = {
            ["gun-turret"] = 1,
            ["laser-turret"] = 1,
            ["land-mine"] = 1
        },
        patterns = {
            "^dimensional%-engineering%-gun%-turret%-(%d+)$",
            "^dimensional%-engineering%-gun%-turret%-sniper%-(%d+)$",
            "^dimensional%-engineering%-laser%-turret%-(%d+)$",
            "^dimensional%-engineering%-laser%-turret%-sniper%-(%d+)$",
            "^dimensional%-engineering%-poison%-turret%-(%d+)$",
            "^dimensional%-engineering%-acid%-turret%-(%d+)$",
            "^dimensional%-engineering%-mortar%-turret%-(%d+)$",
            "^dimensional%-engineering%-robot%-deployer%-(%d+)$",
            "^dimensional%-engineering%-flare%-turret%-(%d+)$",
            "^dimensional%-engineering%-tesla%-turret%-(%d+)$",
            "^dimensional%-engineering%-slow%-turret%-(%d+)$",
            "^dimensional%-engineering%-land%-mine%-(%d+)$",
            "^dimensional%-engineering%-poison%-mine%-(%d+)$",
            "^dimensional%-engineering%-acid%-mine%-(%d+)$"
        }
    },
    {
        id = "trains",
        draw_runtime_tier = true,
        required_mods = { "dimensional-engineering-trains" },
        type_filters = { "locomotive", "cargo-wagon", "fluid-wagon" },
        base_names = {
            ["locomotive"] = 1,
            ["cargo-wagon"] = 1,
            ["fluid-wagon"] = 1
        },
        patterns = {
            "^dimensional%-engineering%-locomotive%-(%d+)$",
            "^dimensional%-engineering%-cargo%-wagon%-(%d+)$",
            "^dimensional%-engineering%-fluid%-wagon%-(%d+)$"
        }
    },
    {
        id = "vehicles",
        draw_runtime_tier = true,
        required_mods = { "dimensional-engineering-vehicles" },
        type_filters = { "car", "spider-vehicle" },
        base_names = {
            ["tank"] = 1,
            ["spidertron"] = 1
        },
        patterns = {
            "^dimensional%-engineering%-tank%-(%d+)$",
            "^dimensional%-engineering%-spidertron%-(%d+)$"
        }
    },
    {
        id = "nuclear",
        draw_runtime_tier = true,
        required_mods = { "dimensional-engineering-nuclear" },
        type_filters = { "heat-pipe" },
        base_names = {
            ["heat-pipe"] = 1
        },
        patterns = {
            "^dimensional%-engineering%-heat%-pipe%-(%d+)$"
        }
    },
    {
        id = "space-age",
        draw_runtime_tier = true,
        required_mods = { "dimensional-engineering-space-age" },
        type_filters = {
            "cargo-landing-pad", "assembling-machine", "lightning-attractor", "reactor",
            "lab", "furnace", "mining-drill", "agricultural-tower", "asteroid-collector",
            "cargo-bay", "fusion-generator", "fusion-reactor", "rocket-silo", "thruster",
            "ammo-turret", "electric-turret"
        },
        base_names = {
            ["cargo-landing-pad"] = 1,
            ["captive-biter-spawner"] = 1,
            ["cryogenic-plant"] = 1,
            ["heating-tower"] = 1,
            ["lightning-rod"] = 1,
            ["foundry"] = 1,
            ["biochamber"] = 1,
            ["crusher"] = 1,
            ["electromagnetic-plant"] = 1,
            ["biolab"] = 1,
            ["recycler"] = 1,
            ["big-mining-drill"] = 1,
            ["agricultural-tower"] = 1,
            ["asteroid-collector"] = 1,
            ["cargo-bay"] = 1,
            ["landing-pad-unloading-bay"] = 1,
            ["fusion-generator"] = 1,
            ["fusion-reactor"] = 1,
            ["rocket-silo"] = 1,
            ["thruster"] = 1,
            ["lightning-collector"] = 1,
            ["railgun-turret"] = 1,
            ["rocket-turret"] = 1,
            ["tesla-turret"] = 1
        },
        patterns = {
            "^dimensional%-engineering%-cargo%-landing%-pad%-(%d+)$",
            "^dimensional%-engineering%-captive%-biter%-spawner%-(%d+)$",
            "^dimensional%-engineering%-cryogenic%-plant%-(%d+)$",
            "^dimensional%-engineering%-heating%-tower%-(%d+)$",
            "^dimensional%-engineering%-lightning%-rod%-(%d+)$",
            "^dimensional%-engineering%-foundry%-(%d+)$",
            "^dimensional%-engineering%-biochamber%-(%d+)$",
            "^dimensional%-engineering%-crusher%-(%d+)$",
            "^dimensional%-engineering%-electromagnetic%-plant%-(%d+)$",
            "^dimensional%-engineering%-biolab%-(%d+)$",
            "^dimensional%-engineering%-recycler%-(%d+)$",
            "^dimensional%-engineering%-big%-mining%-drill%-(%d+)$",
            "^dimensional%-engineering%-agricultural%-tower%-(%d+)$",
            "^dimensional%-engineering%-asteroid%-collector%-(%d+)$",
            "^dimensional%-engineering%-cargo%-bay%-(%d+)$",
            "^dimensional%-engineering%-landing%-pad%-unloading%-bay%-(%d+)$",
            "^dimensional%-engineering%-fusion%-generator%-(%d+)$",
            "^dimensional%-engineering%-fusion%-reactor%-building%-(%d+)$",
            "^dimensional%-engineering%-rocket%-silo%-(%d+)$",
            "^dimensional%-engineering%-thruster%-(%d+)$",
            "^dimensional%-engineering%-lightning%-collector%-(%d+)$",
            "^dimensional%-engineering%-railgun%-turret%-(%d+)$",
            "^dimensional%-engineering%-rocket%-turret%-(%d+)$",
            "^dimensional%-engineering%-tesla%-turret%-sa%-(%d+)$"
        }
    }
}

local function isRuntimeFamilyEnabled(family, activeMods)
    if not family.required_mods then
        return true
    end

    for _, modName in ipairs(family.required_mods) do
        if not activeMods[modName] then
            return false
        end
    end

    return true
end

local function buildRuntimeTypeFilters(families)
    local filters = {}
    local seenTypes = {}

    for _, family in ipairs(families) do
        if family.draw_runtime_tier then
            for _, entityType in ipairs(family.type_filters or {}) do
                if not seenTypes[entityType] then
                    seenTypes[entityType] = true
                    table.insert(filters, { filter = "type", type = entityType })
                end
            end
        end
    end

    return filters
end

local function getTier(entityName, families)
    for _, family in ipairs(families) do
        local baseTier = family.base_names and family.base_names[entityName]
        if baseTier then
            return baseTier
        end

        for _, pattern in ipairs(family.patterns or {}) do
            local tier = string.match(entityName, pattern)
            if tier then
                return tonumber(tier)
            end
        end
    end

    return nil
end

local runtimeTypeFilters = buildRuntimeTypeFilters(runtimeFamilies)

-- Entity name -> tier, for every entity in the game that gets a marker.
local function getEntityTiers(prototypes, activeMods)
    local families = {}
    for _, family in ipairs(runtimeFamilies) do
        if family.draw_runtime_tier and isRuntimeFamilyEnabled(family, activeMods) then
            table.insert(families, family)
        end
    end

    local tiers = {}
    for name in pairs(prototypes.get_entity_filtered(runtimeTypeFilters)) do
        tiers[name] = getTier(name, families)
    end
    return tiers
end

return {
    runtime_type_filters = runtimeTypeFilters,
    get_entity_tiers = getEntityTiers
}
