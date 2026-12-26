-- Changes to vanilla Space Age items for sorting purposes
-- Uses subgroups defined in dimensional-engineering-core

-- Add fast_replaceable_group to vanilla entities and set next_upgrade
-- Foundry (vulcanus)
data.raw["assembling-machine"]["foundry"].fast_replaceable_group = data.raw["assembling-machine"]["foundry"].fast_replaceable_group or "foundry"
data.raw["assembling-machine"]["foundry"].next_upgrade = "dimensional-engineering-foundry-02"

-- Electromagnetic Plant (fulgora)
data.raw["assembling-machine"]["electromagnetic-plant"].fast_replaceable_group = data.raw["assembling-machine"]["electromagnetic-plant"].fast_replaceable_group or "electromagnetic-plant"
data.raw["assembling-machine"]["electromagnetic-plant"].next_upgrade = "dimensional-engineering-electromagnetic-plant-02"

-- Cryogenic Plant (aquilo)
data.raw["assembling-machine"]["cryogenic-plant"].fast_replaceable_group = data.raw["assembling-machine"]["cryogenic-plant"].fast_replaceable_group or "cryogenic-plant"
data.raw["assembling-machine"]["cryogenic-plant"].next_upgrade = "dimensional-engineering-cryogenic-plant-02"

-- Biochamber (gleba)
data.raw["assembling-machine"]["biochamber"].fast_replaceable_group = data.raw["assembling-machine"]["biochamber"].fast_replaceable_group or "biochamber"
data.raw["assembling-machine"]["biochamber"].next_upgrade = "dimensional-engineering-biochamber-02"

-- Cargo Bay (orbit)
data.raw["cargo-bay"]["cargo-bay"].fast_replaceable_group = data.raw["cargo-bay"]["cargo-bay"].fast_replaceable_group or "cargo-bay"
data.raw["cargo-bay"]["cargo-bay"].next_upgrade = "dimensional-engineering-cargo-bay-02"

-- Cargo Landing Pad (orbit)
data.raw["cargo-landing-pad"]["cargo-landing-pad"].fast_replaceable_group = data.raw["cargo-landing-pad"]["cargo-landing-pad"].fast_replaceable_group or "cargo-landing-pad"
data.raw["cargo-landing-pad"]["cargo-landing-pad"].next_upgrade = "dimensional-engineering-cargo-landing-pad-02"

-- Asteroid Collector (orbit)
data.raw["asteroid-collector"]["asteroid-collector"].fast_replaceable_group = data.raw["asteroid-collector"]["asteroid-collector"].fast_replaceable_group or "asteroid-collector"
data.raw["asteroid-collector"]["asteroid-collector"].next_upgrade = "dimensional-engineering-asteroid-collector-02"

-- Crusher (orbit) - type is "assembling-machine"
data.raw["assembling-machine"]["crusher"].fast_replaceable_group = data.raw["assembling-machine"]["crusher"].fast_replaceable_group or "crusher"
data.raw["assembling-machine"]["crusher"].next_upgrade = "dimensional-engineering-crusher-02"

-- Thruster (orbit)
data.raw["thruster"]["thruster"].fast_replaceable_group = data.raw["thruster"]["thruster"].fast_replaceable_group or "thruster"
data.raw["thruster"]["thruster"].next_upgrade = "dimensional-engineering-thruster-02"

-- Agricultural Tower (gleba)
data.raw["agricultural-tower"]["agricultural-tower"].fast_replaceable_group = data.raw["agricultural-tower"]["agricultural-tower"].fast_replaceable_group or "agricultural-tower"
data.raw["agricultural-tower"]["agricultural-tower"].next_upgrade = "dimensional-engineering-agricultural-tower-02"

-- Captive Biter Spawner (gleba) - type is "assembling-machine"
data.raw["assembling-machine"]["captive-biter-spawner"].fast_replaceable_group = data.raw["assembling-machine"]["captive-biter-spawner"].fast_replaceable_group or "captive-biter-spawner"
data.raw["assembling-machine"]["captive-biter-spawner"].next_upgrade = "dimensional-engineering-captive-biter-spawner-02"

-- Recycler (fulgora) - type is "furnace" (from quality mod)
data.raw["furnace"]["recycler"].fast_replaceable_group = data.raw["furnace"]["recycler"].fast_replaceable_group or "recycler"
data.raw["furnace"]["recycler"].next_upgrade = "dimensional-engineering-recycler-02"

-- Big Mining Drill (vulcanus)
data.raw["mining-drill"]["big-mining-drill"].fast_replaceable_group = data.raw["mining-drill"]["big-mining-drill"].fast_replaceable_group or "big-mining-drill"
data.raw["mining-drill"]["big-mining-drill"].next_upgrade = "dimensional-engineering-big-mining-drill-02"

-- Heating Tower (aquilo) - type is "reactor"
data.raw["reactor"]["heating-tower"].fast_replaceable_group = data.raw["reactor"]["heating-tower"].fast_replaceable_group or "heating-tower"
data.raw["reactor"]["heating-tower"].next_upgrade = "dimensional-engineering-heating-tower-02"

-- Fusion Reactor (aquilo) - type is "fusion-reactor"
data.raw["fusion-reactor"]["fusion-reactor"].fast_replaceable_group = data.raw["fusion-reactor"]["fusion-reactor"].fast_replaceable_group or "fusion-reactor"
data.raw["fusion-reactor"]["fusion-reactor"].next_upgrade = "dimensional-engineering-fusion-reactor-building-02"

-- Fusion Generator (aquilo) - type is "fusion-generator"
data.raw["fusion-generator"]["fusion-generator"].fast_replaceable_group = data.raw["fusion-generator"]["fusion-generator"].fast_replaceable_group or "fusion-generator"
data.raw["fusion-generator"]["fusion-generator"].next_upgrade = "dimensional-engineering-fusion-generator-02"

-- Biolab (Space Age) - type is "lab"
data.raw["lab"]["biolab"].fast_replaceable_group = data.raw["lab"]["biolab"].fast_replaceable_group or "biolab"
data.raw["lab"]["biolab"].next_upgrade = "dimensional-engineering-biolab-02"

-- Space Age turrets (only when dimensional-engineering-battlefield is active)
if mods["dimensional-engineering-battlefield"] then
    -- Tesla Turret (Space Age) - type is "electric-turret"
    data.raw["electric-turret"]["tesla-turret"].fast_replaceable_group = data.raw["electric-turret"]["tesla-turret"].fast_replaceable_group or "tesla-turret"
    data.raw["electric-turret"]["tesla-turret"].next_upgrade = "dimensional-engineering-tesla-turret-sa-02"

    -- Railgun Turret (Space Age) - type is "ammo-turret"
    data.raw["ammo-turret"]["railgun-turret"].fast_replaceable_group = data.raw["ammo-turret"]["railgun-turret"].fast_replaceable_group or "railgun-turret"
    data.raw["ammo-turret"]["railgun-turret"].next_upgrade = "dimensional-engineering-railgun-turret-02"

    -- Rocket Turret (Space Age) - type is "ammo-turret"
    data.raw["ammo-turret"]["rocket-turret"].fast_replaceable_group = data.raw["ammo-turret"]["rocket-turret"].fast_replaceable_group or "rocket-turret"
    data.raw["ammo-turret"]["rocket-turret"].next_upgrade = "dimensional-engineering-rocket-turret-02"
end
