-- Dimensional Engineering used to be 5Dim's mod. The old mods became empty
-- bridges in 2.1.99; an older, full copy loaded next to these mods would add
-- every machine twice, so stop with a clear message instead.
for modName, version in pairs(mods) do
    if string.sub(modName, 1, 5) == "5dim_" and helpers.compare_versions(version, "2.1.99") < 0 then
        error("\n" .. modName .. " " .. version .. " is an old 5Dim's mod. Dimensional Engineering replaces it: "
            .. "update " .. modName .. " to 2.1.99 or newer, or disable it.")
    end
end

--Item group
require("prototypes.vanilla-sort-snapshot")

if settings.startup["dimensional-engineering-vanilla-tier-icons"].value then
    require("prototypes.vanilla-icons-snapshot")
end

require("prototypes.item-groups-energy")
require("prototypes.item-groups-logistic")
require("prototypes.item-groups-mining")
require("prototypes.item-groups-module")
require("prototypes.item-groups-nuclear")
require("prototypes.item-groups-transport")
require("prototypes.item-groups-trains")
require("prototypes.item-groups-decorative")
require("prototypes.item-groups-vehicles")
require("prototypes.item-groups-armor")
require("prototypes.item-groups-equipment")
require("prototypes.item-groups-plates")
require("prototypes.item-groups-intermediate")
require("prototypes.item-groups-defense")
require("prototypes.item-groups-liquids")

-- Planets

if mods["space-age"] then
    require("prototypes.item-groups-planet-orbit")
    -- require("prototypes.item-groups-planet-nauvis")
    require("prototypes.item-groups-planet-gleba")
    require("prototypes.item-groups-planet-vulcanus")
    require("prototypes.item-groups-planet-fulgora")
    require("prototypes.item-groups-planet-aquilo")

    if mods["dimensional-engineering-yeters"] then
        require("prototypes.item-groups-planet-yeters")
    end
end

--Tech
-- Extra toolbelt techs were removed from the active load order.

-- Changes
require("prototypes.changes")
