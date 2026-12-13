-- Yeters reuses entities, decoratives and tiles from the other planets in its
-- map_gen_settings. Factorio refuses to load if one of them has no autoplace,
-- and some mods remove it late (Alien Biomes drops the autoplace of every
-- tree, water-cane included). Whatever lost its autoplace is left out.

local yeters = data.raw.planet and data.raw.planet["yeters"]
local autoplaceSettings = yeters and yeters.map_gen_settings and yeters.map_gen_settings.autoplace_settings

if autoplaceSettings then
    local placeable = { entity = {}, decorative = {}, tile = {} }
    for prototypeType, prototypes in pairs(data.raw) do
        local category = "entity"
        if prototypeType == "tile" then
            category = "tile"
        elseif prototypeType == "optimized-decorative" then
            category = "decorative"
        end
        for name, prototype in pairs(prototypes) do
            if type(prototype) == "table" and prototype.autoplace then
                placeable[category][name] = true
            end
        end
    end

    for category, names in pairs(placeable) do
        local group = autoplaceSettings[category]
        if group and group.settings then
            for name in pairs(group.settings) do
                if not names[name] then
                    group.settings[name] = nil
                end
            end
        end
    end
end
