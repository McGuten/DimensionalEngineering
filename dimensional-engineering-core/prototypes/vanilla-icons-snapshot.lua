-- Records the icon of every prototype before Dimensional Engineering repaints
-- anything. With the "vanilla tier icons" setting on,
-- prototypes/vanilla-tier-icons.lua uses it in data-final-fixes to swap the
-- recolored tier icons for the base game icon plus the tier badge. The data
-- stage shares one Lua state, so a global carries the record across stages.

local snapshot = {}

for typeName, prototypes in pairs(data.raw) do
    for name, prototype in pairs(prototypes) do
        if type(prototype) == "table" and (prototype.icons or prototype.icon) then
            snapshot[typeName] = snapshot[typeName] or {}
            if prototype.icons then
                snapshot[typeName][name] = { icons = table.deepcopy(prototype.icons) }
            else
                snapshot[typeName][name] = {
                    icons = { { icon = prototype.icon, icon_size = prototype.icon_size or 64 } }
                }
            end
        end
    end
end

DimensionalEngineeringVanillaIcons = snapshot
