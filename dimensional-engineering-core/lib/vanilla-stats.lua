-------------------------------------------------------------------------------
-- Valores vanilla leidos del propio juego
--
-- Los objetos vanilla no se modifican (los modulos son la unica excepcion) y las
-- curvas de tiers arrancan del valor que tenga Factorio en ese momento. Asi un
-- parche que cambie una maquina arrastra tambien a sus tiers, en vez de quedar
-- pisado por un numero copiado aqui a mano.
--
--   local vanilla = VanillaStats.of("assembling-machine", "chemical-plant")
--   local baseSpeed = vanilla("crafting_speed", 1)
--   local baseEnergy = vanilla("energy_usage", 210, "kW")
--
-- El segundo argumento solo se usa si Factorio no define ese campo o el
-- prototipo no existe (sin Space Age, por ejemplo).
-------------------------------------------------------------------------------

local VanillaStats = {}

local prefixes = { [""] = 1, k = 1e3, M = 1e6, G = 1e9, T = 1e12, P = 1e15 }

-- "1.5MJ" -> 1500 con unidad "kJ"
local function parseEnergy(value, unit)
    local number, prefix = tostring(value):match("^%s*([%d%.]+)%s*([kKMGTP]?)[JW]%s*$")
    if not number then
        return nil
    end
    prefix = prefix == "K" and "k" or prefix
    local target = prefixes[unit:sub(1, -2)]
    -- Redondeo para no arrastrar restos de coma flotante de la conversion
    return tonumber(string.format("%.10g", tonumber(number) * prefixes[prefix] / target))
end

local function read(prototype, path)
    local value = prototype
    for key in path:gmatch("[^%.]+") do
        if type(value) ~= "table" then
            return nil
        end
        value = value[key]
    end
    return value
end

-- @param prototypeType, name: prototipo vanilla del que parte la curva
-- @return function(path, fallback, unit): numero que tiene ese campo en Factorio
function VanillaStats.of(prototypeType, name)
    local prototype = data.raw[prototypeType] and data.raw[prototypeType][name]

    return function(path, fallback, unit)
        local value = read(prototype, path)
        if value ~= nil and unit then
            value = parseEnergy(value, unit)
        end
        if type(value) ~= "number" then
            return fallback
        end
        return value
    end
end

return VanillaStats
