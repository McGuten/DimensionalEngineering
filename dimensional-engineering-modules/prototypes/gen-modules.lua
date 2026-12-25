-------------------------------------------------------------------------------
-- Dimensional Engineering Module - Module Generation
-- Uses the centralized cost system from dimensional-engineering-core
-------------------------------------------------------------------------------

require("__dimensional-engineering-core__.lib.module.generation-module")

local CostConfig = require("__dimensional-engineering-core__.lib.costs.config")
local CostCalculator = require("__dimensional-engineering-core__.lib.costs.calculator")
local RecipeTemplates = require("__dimensional-engineering-core__.lib.recipe-templates")

-------------------------------------------------------------------------------
-- BASE CONFIGURATION
-------------------------------------------------------------------------------

local baseTime = 5
local baseTechCount = 50

local moduleTypes = { "speed", "effectivity", "productivity", "quality", "merged" }

-- Los modulos 1-3 son los de Factorio y no se tocan. Del 4 al 10 cada efecto sube
-- en linea recta desde el valor vanilla del 3 hasta el tope del 10, redondeado hacia
-- arriba a multiplos de `step`. El tope es lo que mantiene la curva contenida: los
-- modulos se multiplican con los huecos y los faros.
local lastVanillaTier = 3
local vanillaModules = {
    speed = "speed-module",
    effectivity = "efficiency-module",
    productivity = "productivity-module",
    quality = "quality-module"
}

-- fallback: valor del modulo 3 si Factorio no lo define (sin Quality, por ejemplo)
local moduleEffectCurves = {
    speed = {
        speed = { top = 1.50, step = 0.05, fallback = 0.50 },
        consumption = { top = 2.50, step = 0.05, fallback = 0.70 }
    },
    effectivity = {
        consumption = { top = -1.50, step = 0.05, fallback = -0.50 }
    },
    productivity = {
        productivity = { top = 0.20, step = 0.005, fallback = 0.10 },
        consumption = { top = 1.80, step = 0.05, fallback = 0.80 },
        pollution = { top = 0.20, step = 0.005, fallback = 0.10 },
        speed = { top = -0.30, step = 0.01, fallback = -0.15 }
    },
    quality = {
        quality = { top = 0.054, step = 0.002, fallback = 0.025 }
    }
}

local function roundEffect(value)
    -- Factorio guarda los efectos con cuatro decimales
    return tonumber(string.format("%.4f", value))
end

local function getCurveValue(base, curve, tier)
    local sign = curve.top < 0 and -1 or 1
    local from = base * sign
    -- Si Factorio llegara a superar el tope, la curva se queda en su valor
    local top = math.max(curve.top * sign, from)
    local value = from + (top - from) * (tier - lastVanillaTier) / (10 - lastVanillaTier)

    return roundEffect(sign * math.min(math.ceil(value / curve.step - 1e-6) * curve.step, top))
end

local function getModuleEffects(tier)
    local effects = {}

    for moduleType, vanillaName in pairs(vanillaModules) do
        local vanillaTier = math.min(tier, lastVanillaTier)
        local name = vanillaTier == 1 and vanillaName or (vanillaName .. "-" .. vanillaTier)
        local vanillaModule = data.raw.module[name]
        local vanillaEffect = vanillaModule and vanillaModule.effect or {}

        if tier <= lastVanillaTier then
            effects[moduleType] = table.deepcopy(vanillaEffect)
        else
            effects[moduleType] = {}
            for effect, curve in pairs(moduleEffectCurves[moduleType]) do
                effects[moduleType][effect] = getCurveValue(vanillaEffect[effect] or curve.fallback, curve, tier)
            end
        end
    end

    return effects
end

local defaultModuleTechCounts = {
    [1] = 60,
    [2] = 120,
    [3] = 320,
    [4] = 700,
    [5] = 1100,
    [6] = 1600,
    [7] = 2200,
    [8] = 3000,
    [9] = 3900,
    [10] = 5000
}

-- Merged module research is pegged at ~2x the default module count so it always
-- reads as a clear premium over the three standard modules it combines.
local mergedModuleTechCounts = {
    [1] = 120,
    [2] = 240,
    [3] = 640,
    [4] = 1400,
    [5] = 2200,
    [6] = 3200,
    [7] = 4400,
    [8] = 6000,
    [9] = 7800,
    [10] = 10000
}

local moduleSpaceAgeMaterials = {
    speed = {
        [6] = { name = "calcite", amount = 8 },
        [7] = { name = "tungsten-plate", amount = 6 },
        [8] = { name = "holmium-plate", amount = 8, category = "electromagnetics" },
        [9] = { name = "supercapacitor", amount = 4, category = "electromagnetics" },
        [10] = { name = "quantum-processor", amount = 4, category = "cryogenics" }
    },
    effectivity = {
        [6] = { name = "calcite", amount = 8 },
        [7] = { name = "tungsten-plate", amount = 6 },
        [8] = { name = "holmium-plate", amount = 8, category = "electromagnetics" },
        [9] = { name = "supercapacitor", amount = 4, category = "electromagnetics" },
        [10] = { name = "quantum-processor", amount = 4, category = "cryogenics" }
    },
    productivity = {
        [6] = { name = "calcite", amount = 8 },
        [7] = { name = "tungsten-plate", amount = 6 },
        [8] = { name = "holmium-plate", amount = 8, category = "electromagnetics" },
        [9] = { name = "supercapacitor", amount = 4, category = "electromagnetics" },
        [10] = { name = "quantum-processor", amount = 4, category = "cryogenics" }
    },
    quality = {
        [6] = { name = "calcite", amount = 8 },
        [7] = { name = "tungsten-plate", amount = 6 },
        [8] = { name = "holmium-plate", amount = 8, category = "electromagnetics" },
        [9] = { name = "supercapacitor", amount = 4, category = "electromagnetics" },
        [10] = { name = "quantum-processor", amount = 4, category = "cryogenics" }
    }
}

local moduleSpaceAgeSciencePacks = {
    speed = {
        [8] = { "space-science-pack", "electromagnetic-science-pack" },
        [9] = { "space-science-pack", "electromagnetic-science-pack" },
        [10] = { "space-science-pack", "cryogenic-science-pack" }
    },
    effectivity = {
        [8] = { "space-science-pack", "electromagnetic-science-pack" },
        [9] = { "space-science-pack", "electromagnetic-science-pack" },
        [10] = { "space-science-pack", "cryogenic-science-pack" }
    },
    productivity = {
        [8] = { "space-science-pack", "electromagnetic-science-pack" },
        [9] = { "space-science-pack", "electromagnetic-science-pack" },
        [10] = { "space-science-pack", "cryogenic-science-pack" }
    },
    quality = {
        [8] = { "space-science-pack", "electromagnetic-science-pack" },
        [9] = { "space-science-pack", "electromagnetic-science-pack" },
        [10] = { "space-science-pack", "cryogenic-science-pack" }
    },
    merged = {
        [8] = { "space-science-pack", "electromagnetic-science-pack" },
        [9] = { "space-science-pack", "electromagnetic-science-pack" },
        [10] = { "space-science-pack", "cryogenic-science-pack" }
    }
}

local moduleDeltaPrerequisites = {
    speed = {
        [4] = "battery",
        [5] = "low-density-structure",
        [6] = "electric-engine",
        [7] = "robotics",
        [8] = "rocket-fuel",
        [9] = "nuclear-power",
        [10] = "rocket-silo"
    },
    effectivity = {
        [4] = "battery",
        [5] = "low-density-structure",
        [6] = "electric-engine",
        [7] = "robotics",
        [8] = "rocket-fuel",
        [9] = "nuclear-power",
        [10] = "rocket-silo"
    },
    productivity = {
        [4] = "battery",
        [5] = "low-density-structure",
        [6] = "electric-engine",
        [7] = "robotics",
        [8] = "rocket-fuel",
        [9] = "nuclear-power",
        [10] = "rocket-silo"
    },
    quality = {
        [4] = "battery",
        [5] = "low-density-structure",
        [6] = "electric-engine",
        [7] = "robotics",
        [8] = "rocket-fuel",
        [9] = "nuclear-power",
        [10] = "rocket-silo"
    },
    merged = {
        [4] = "battery",
        [5] = "low-density-structure",
        [6] = "electric-engine",
        [7] = "robotics",
        [8] = "rocket-fuel",
        [9] = "nuclear-power",
        [10] = "rocket-silo"
    }
}

local moduleSpaceAgeDeltaPrerequisites = {
    speed = {
        [6] = "calcite-processing",
        [7] = "tungsten-steel",
        [8] = "holmium-processing",
        [9] = "electromagnetic-plant",
        [10] = "quantum-processor"
    },
    effectivity = {
        [6] = "calcite-processing",
        [7] = "tungsten-steel",
        [8] = "holmium-processing",
        [9] = "electromagnetic-plant",
        [10] = "quantum-processor"
    },
    productivity = {
        [6] = "calcite-processing",
        [7] = "tungsten-steel",
        [8] = "holmium-processing",
        [9] = "electromagnetic-plant",
        [10] = "quantum-processor"
    },
    quality = {
        [6] = "calcite-processing",
        [7] = "tungsten-steel",
        [8] = "holmium-processing",
        [9] = "electromagnetic-plant",
        [10] = "quantum-processor"
    }
}

local moduleReplaceableDeltaTypes = {
    speed = true,
    effectivity = true,
    productivity = true,
    quality = true,
    merged = false
}

local function copyPrerequisites(values)
    local result = {}

    if not values then
        return result
    end

    for _, value in ipairs(values) do
        table.insert(result, value)
    end

    return result
end

local function addPrerequisiteIfMissing(prerequisites, prerequisite)
    if not prerequisite then
        return
    end

    for _, current in ipairs(prerequisites) do
        if current == prerequisite then
            return
        end
    end

    table.insert(prerequisites, prerequisite)
end

local function getModuleDeltaPrerequisite(moduleType, tier)
    if CostConfig.shouldUseSpaceAgeMaterials() and moduleSpaceAgeDeltaPrerequisites[moduleType] and moduleSpaceAgeDeltaPrerequisites[moduleType][tier] then
        return moduleSpaceAgeDeltaPrerequisites[moduleType][tier]
    end

    if moduleDeltaPrerequisites[moduleType] then
        return moduleDeltaPrerequisites[moduleType][tier]
    end

    return nil
end

-------------------------------------------------------------------------------
-- TIER DEFINITIONS
-- Each tier defines: order, vanilla flag, time craft
-------------------------------------------------------------------------------

local tierConfig = {
    [1]  = { order = "a", isVanilla = true,  timeCraft = 5 },
    [2]  = { order = "b", isVanilla = true,  timeCraft = 10 },
    [3]  = { order = "c", isVanilla = true,  timeCraft = 15 },
    [4]  = { order = "d", isVanilla = false, timeCraft = 20 },
    [5]  = { order = "e", isVanilla = false, timeCraft = 25 },
    [6]  = { order = "f", isVanilla = false, timeCraft = 30 },
    [7]  = { order = "g", isVanilla = false, timeCraft = 35 },
    [8]  = { order = "h", isVanilla = false, timeCraft = 40 },
    [9]  = { order = "i", isVanilla = false, timeCraft = 45 },
    [10] = { order = "j", isVanilla = false, timeCraft = 50 }
}

-------------------------------------------------------------------------------
-- TECHNOLOGY CONFIGURATION BY TIER
-------------------------------------------------------------------------------

local techConfig = {
    [1] = {
        count = baseTechCount * 1,
        basePacks = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 }
        },
        prerequisites = {
            merged = { "speed-module", "efficiency-module", "productivity-module" }
        }
    },
    [2] = {
        count = baseTechCount * 1.5,
        basePacks = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 }
        },
        prerequisites = {
            merged = { "dimensional-engineering-merged-module-1", "speed-module-2", "efficiency-module-2", "productivity-module-2" }
        }
    },
    [3] = {
        count = baseTechCount * 6,
        basePacks = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 },
            { "production-science-pack", 1 }
        },
        prerequisites = {
            merged = { "dimensional-engineering-merged-module-2", "speed-module-3", "efficiency-module-3", "productivity-module-3" }
        }
    },
    [4] = {
        count = baseTechCount * 9,
        basePacks = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 },
            { "production-science-pack", 1 }
        },
        prerequisites = {
            speed = { "speed-module-3" },
            effectivity = { "efficiency-module-3" },
            productivity = { "productivity-module-3" },
            quality = { "quality-module-3" },
            merged = { "dimensional-engineering-merged-module-3", "dimensional-engineering-speed-module-4", "dimensional-engineering-efficiency-module-4", "dimensional-engineering-productivity-module-4" }
        }
    },
    [5] = {
        count = baseTechCount * 12,
        basePacks = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 },
            { "production-science-pack", 1 },
            { "utility-science-pack", 1 }
        },
        prerequisites = {
            speed = { "dimensional-engineering-speed-module-4" },
            effectivity = { "dimensional-engineering-efficiency-module-4" },
            productivity = { "dimensional-engineering-productivity-module-4" },
            quality = { "dimensional-engineering-quality-module-4" },
            merged = { "dimensional-engineering-merged-module-4", "dimensional-engineering-speed-module-5", "dimensional-engineering-efficiency-module-5", "dimensional-engineering-productivity-module-5" }
        }
    },
    [6] = {
        count = baseTechCount * 15,
        basePacks = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 },
            { "production-science-pack", 1 },
            { "utility-science-pack", 1 }
        },
        prerequisites = {
            speed = { "dimensional-engineering-speed-module-5" },
            effectivity = { "dimensional-engineering-efficiency-module-5" },
            productivity = { "dimensional-engineering-productivity-module-5" },
            quality = { "dimensional-engineering-quality-module-5" },
            merged = { "dimensional-engineering-merged-module-5", "dimensional-engineering-speed-module-6", "dimensional-engineering-efficiency-module-6", "dimensional-engineering-productivity-module-6" }
        }
    },
    [7] = {
        count = baseTechCount * 18,
        basePacks = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 },
            { "production-science-pack", 1 },
            { "utility-science-pack", 1 }
        },
        prerequisites = {
            speed = { "dimensional-engineering-speed-module-6" },
            effectivity = { "dimensional-engineering-efficiency-module-6" },
            productivity = { "dimensional-engineering-productivity-module-6" },
            quality = { "dimensional-engineering-quality-module-6" },
            merged = { "dimensional-engineering-merged-module-6", "dimensional-engineering-speed-module-7", "dimensional-engineering-efficiency-module-7", "dimensional-engineering-productivity-module-7" }
        }
    },
    [8] = {
        count = baseTechCount * 21,
        basePacks = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 },
            { "production-science-pack", 1 },
            { "utility-science-pack", 1 },
            { "space-science-pack", 1 }
        },
        prerequisites = {
            speed = { "dimensional-engineering-speed-module-7" },
            effectivity = { "dimensional-engineering-efficiency-module-7" },
            productivity = { "dimensional-engineering-productivity-module-7" },
            quality = { "dimensional-engineering-quality-module-7" },
            merged = { "dimensional-engineering-merged-module-7", "dimensional-engineering-speed-module-8", "dimensional-engineering-efficiency-module-8", "dimensional-engineering-productivity-module-8" }
        }
    },
    [9] = {
        count = baseTechCount * 24,
        basePacks = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 },
            { "production-science-pack", 1 },
            { "utility-science-pack", 1 },
            { "space-science-pack", 1 }
        },
        prerequisites = {
            speed = { "dimensional-engineering-speed-module-8" },
            effectivity = { "dimensional-engineering-efficiency-module-8" },
            productivity = { "dimensional-engineering-productivity-module-8" },
            quality = { "dimensional-engineering-quality-module-8" },
            merged = { "dimensional-engineering-merged-module-8", "dimensional-engineering-speed-module-9", "dimensional-engineering-efficiency-module-9", "dimensional-engineering-productivity-module-9" }
        }
    },
    [10] = {
        count = baseTechCount * 27,
        basePacks = {
            { "automation-science-pack", 1 },
            { "logistic-science-pack", 1 },
            { "chemical-science-pack", 1 },
            { "production-science-pack", 1 },
            { "utility-science-pack", 1 },
            { "space-science-pack", 1 }
        },
        prerequisites = {
            speed = { "dimensional-engineering-speed-module-9" },
            effectivity = { "dimensional-engineering-efficiency-module-9" },
            productivity = { "dimensional-engineering-productivity-module-9" },
            quality = { "dimensional-engineering-quality-module-9" },
            merged = { "dimensional-engineering-merged-module-9", "dimensional-engineering-speed-module-10", "dimensional-engineering-efficiency-module-10", "dimensional-engineering-productivity-module-10" }
        }
    }
}

-------------------------------------------------------------------------------
-- HELPER FUNCTION: Build module ingredients
-------------------------------------------------------------------------------

local function buildModuleIngredients(tier)
    local ingredients = {
        speed = {},
        effectivity = {},
        productivity = {},
        quality = {},
        merged = {}
    }

    for _, moduleType in ipairs(moduleTypes) do
        local baseIngredients

        if moduleType == "quality" and not mods["quality"] then
            baseIngredients = {}
        elseif moduleType == "merged" then
            baseIngredients = RecipeTemplates.getMergedModuleIngredients(tier)
        else
            baseIngredients = RecipeTemplates.getModuleIngredients(moduleType, tier)
        end

        ingredients[moduleType] = CostCalculator.processIngredients(baseIngredients, tier, {
            skipTierScaling = true,
            spaceAgeMaterialOverrides = moduleSpaceAgeMaterials[moduleType],
            replaceSpaceAgeDelta = moduleReplaceableDeltaTypes[moduleType] or false
        })
    end
    
    return ingredients
end

local function buildPacksByType(basePacks, tier)
    local packsByType = {}

    for _, moduleType in ipairs(moduleTypes) do
        packsByType[moduleType] = CostCalculator.getTechPacks(basePacks, tier, {
            spaceAgePackOverrides = moduleSpaceAgeSciencePacks[moduleType],
            forceSpaceAgePackOverrides = CostConfig.shouldUseSpaceAgeMaterials()
        })
    end

    return packsByType
end

local function buildRecipeCategories(tier)
    local categories = {}

    for _, moduleType in ipairs(moduleTypes) do
        categories[moduleType] = CostCalculator.getSpaceAgeRecipeCategory(tier, moduleSpaceAgeMaterials[moduleType])
    end

    return categories
end

local function buildTechCountsByType(tier)
    local counts = {}

    for _, moduleType in ipairs(moduleTypes) do
        if moduleType == "merged" then
            counts[moduleType] = CostCalculator.scaleAbsoluteTechCount(mergedModuleTechCounts[tier])
        else
            counts[moduleType] = CostCalculator.scaleAbsoluteTechCount(defaultModuleTechCounts[tier])
        end
    end

    return counts
end

local function buildPrerequisitesByType(prerequisitesByType, tier)
    local result = {}

    for _, moduleType in ipairs(moduleTypes) do
        result[moduleType] = copyPrerequisites(prerequisitesByType[moduleType])
        addPrerequisiteIfMissing(result[moduleType], getModuleDeltaPrerequisite(moduleType, tier))
    end

    return result
end

-------------------------------------------------------------------------------
-- GENERATION LOOP
-------------------------------------------------------------------------------

for tier = 1, 10 do
    local config = tierConfig[tier]
    local tierNum = string.format("%02d", tier)
    local tc = techConfig[tier]
    
    -- Build ingredients
    local ingredients = buildModuleIngredients(tier)
    
    -- Build effects based on tier
    local effects = getModuleEffects(tier)
    
    -- Build tech configuration
    local tech = {
        number = tier,
        count = CostCalculator.scaleAbsoluteTechCount(defaultModuleTechCounts[tier]),
        countsByType = buildTechCountsByType(tier),
        packs = CostCalculator.getTechPacks(tc.basePacks, tier, { skipSpaceAgePacks = true }),
        packsByType = buildPacksByType(tc.basePacks, tier),
        prerequisites = buildPrerequisitesByType(tc.prerequisites, tier)
    }
    
    -- Generate the modules
    genModules {
        number = tierNum,
        order = config.order,
        effects = effects,
        tier = tier,
        timeCraft = config.timeCraft,
        -- Merged module takes ~1.5x longer to craft than the standard trio,
        -- reinforcing it as a premium option rather than a default.
        timeCraftMerged = config.timeCraft * 1.5,
        new = not config.isVanilla,
        ingredients = ingredients,
        recipeCategories = buildRecipeCategories(tier),
        tech = tech
    }
end

-------------------------------------------------------------------------------
-- STANDALONE POLLUTION MODULE
-------------------------------------------------------------------------------

local itemPollution = table.deepcopy(data.raw.module["speed-module"])
local recipePollution = table.deepcopy(data.raw.recipe["speed-module"])
local techPollution = table.deepcopy(data.raw.technology["speed-module"])

itemPollution.name = "dimensional-engineering-pollution-module"
itemPollution.icon = "__dimensional-engineering-modules__/graphics/icons/pollution-module/pollution-module-01.png"
itemPollution.subgroup = "pollution"
itemPollution.order = "a"
itemPollution.effect = {
    pollution = -0.08
}
itemPollution.tier = 1
itemPollution.localised_description = nil

recipePollution.name = itemPollution.name
recipePollution.icon = itemPollution.icon
recipePollution.icon_size = 64
recipePollution.enabled = false
recipePollution.ingredients = {
    { type = "item", name = "electronic-circuit", amount = 5 }
}
recipePollution.results = {
    { type = "item", name = itemPollution.name, amount = 1 }
}
recipePollution.energy_required = 5

techPollution.name = "dimensional-engineering-pollution-module"
techPollution.icon = itemPollution.icon
techPollution.icon_size = 64
techPollution.icons = nil
techPollution.unit.count = 20
techPollution.unit.ingredients = {
    { "automation-science-pack", 1 }
}
techPollution.prerequisites = { "electronics" }
techPollution.effects = {
    {
        type = "unlock-recipe",
        recipe = itemPollution.name
    }
}

data:extend({ itemPollution, recipePollution, techPollution })

