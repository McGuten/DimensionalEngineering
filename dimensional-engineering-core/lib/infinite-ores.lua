-- Yield of the resources that the "Infinite ores" setting makes infinite.
--
-- An infinite resource yields amount / normal, so `normal` is what a tile of a
-- typical patch holds: that patch then gives the same as finite ore. Values come
-- from the default map generation, between the starting area and the patches a few
-- hundred tiles away. Richer patches yield more until they wear down to `minimum`.
local InfiniteOres = {}

local NORMAL = {
    ["tungsten-ore"] = 2000,
    ["uranium-ore"] = 4000,
    ["scrap"] = 40000,
    ["lithium-brine"] = 300000
}
local DEFAULT_NORMAL = 1000
local DEFAULT_FLUID_NORMAL = 300000 -- same as crude oil
local WORN_OUT_YIELD = 0.15

local function getNormal(name, isFluid)
    return NORMAL[name] or (isFluid and DEFAULT_FLUID_NORMAL or DEFAULT_NORMAL)
end

local function getMinimum(normal, fullYield)
    return fullYield and normal or math.floor(normal * WORN_OUT_YIELD)
end

local function givesFluid(products)
    for _, product in pairs(products or {}) do
        if product.type == "fluid" then
            return true
        end
    end
    return false
end

-- Data stage
function InfiniteOres.apply(resource, fullYield)
    resource.infinite = true
    resource.normal = getNormal(resource.name, givesFluid(resource.minable and resource.minable.results))
    resource.minimum = getMinimum(resource.normal, fullYield)
end

-------------------------------------------------------------------------------
-- Runtime
-- `minimum` only stops a tile from wearing down further: Factorio leaves a tile that
-- starts below it as it is. These functions raise those tiles, both in poor patches of
-- a new chunk and in games where the ore wore down with an older, lower minimum.
-------------------------------------------------------------------------------

-- Resources made infinite by the setting, not the ones that already were (crude oil).
local function getAffected()
    local names = {}
    if not settings.startup["dimensional-engineering-ores"].value then
        return names
    end

    local fullYield = settings.startup["dimensional-engineering-yield"].value
    for name, prototype in pairs(prototypes.get_entity_filtered({ { filter = "type", type = "resource" } })) do
        local normal = getNormal(name, givesFluid(prototype.mineable_properties.products))
        if prototype.infinite_resource and prototype.normal_resource_amount == normal and
            prototype.minimum_resource_amount == getMinimum(normal, fullYield) then
            names[#names + 1] = name
        end
    end
    return names
end

function InfiniteOres.raisePoorTiles(surface, area)
    local names = getAffected()
    if #names == 0 then
        return
    end

    for _, ore in pairs(surface.find_entities_filtered({ type = "resource", name = names, area = area })) do
        local minimum = ore.prototype.minimum_resource_amount
        if ore.amount < minimum then
            ore.amount = minimum
        end
    end
end

function InfiniteOres.raisePoorTilesEverywhere()
    for _, surface in pairs(game.surfaces) do
        InfiniteOres.raisePoorTiles(surface)
    end
end

return InfiniteOres
