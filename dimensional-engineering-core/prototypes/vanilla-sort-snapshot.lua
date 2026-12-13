-- Records where every item, fluid and recipe sits in the crafting menu before
-- Dimensional Engineering moves anything. With the "vanilla crafting tabs"
-- setting on, prototypes/vanilla-crafting-tabs.lua uses it in data-final-fixes
-- to put things back. The data stage shares one Lua state, so a global carries
-- the record across stages.

local snapshot = { groups = {}, prototypes = {} }

for name in pairs(data.raw["item-group"]) do
    snapshot.groups[name] = true
end

for typeName in pairs(defines.prototypes.item) do
    snapshot.prototypes[typeName] = {}
end
snapshot.prototypes.fluid = {}
snapshot.prototypes.recipe = {}

for typeName, entries in pairs(snapshot.prototypes) do
    for name, prototype in pairs(data.raw[typeName] or {}) do
        entries[name] = { subgroup = prototype.subgroup or false, order = prototype.order or false }
    end
end

DimensionalEngineeringVanillaSort = snapshot
