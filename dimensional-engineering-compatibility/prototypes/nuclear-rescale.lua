-- Krastorio 2 y Dimensional Engineering Nuclear: los tiers de Dimensional Engineering de reactor, intercambiador y
-- tuberia de calor escalan desde la entidad vanilla tal como la deja K2.
--
-- Sin esto, K2 sube el MK1 (reactor de 250 MW, intercambiador de 50 MW y vapor
-- a 415 grados, tuberia de 6 GW) y los MK2+ siguen calculados sobre la vanilla
-- original, muy por debajo del MK1. Aqui cada tier conserva su proporcion
-- respecto a la vanilla, pero sobre la base nueva. Los valores de partida los
-- guarda nuclear-base.lua en la fase data.
--
-- Las turbinas no se tocan: K2 no cambia la turbina vanilla, solo la capacidad
-- calorifica del vapor, que ya afecta a todos los tiers por igual.

local util = require("util")
local NuclearFields = require("prototypes.nuclear-fields")

local snapshot = FiveDimCompatNuclearBase or {}

local function getParent(prototype, path)
    local parent = prototype
    for index = 1, #path - 1 do
        parent = parent[path[index]]
        if type(parent) ~= "table" then
            return nil
        end
    end
    return parent
end

local function getPath(prototype, path)
    local parent = getParent(prototype, path)
    return parent and parent[path[#path]]
end

-- Energia y potencia se comparan en julios (por tick en el caso de potencia).
local function toNumber(value, kind)
    if kind == "power" or kind == "energy" then
        if type(value) ~= "string" then
            return nil
        end
        local ok, parsed = pcall(util.parse_energy, value)
        return ok and parsed or nil
    end
    return type(value) == "number" and value or nil
end

local function fromNumber(value, kind)
    if kind == "power" then
        return string.format("%.10g", value * 60) .. "W"
    elseif kind == "energy" then
        return string.format("%.10g", value) .. "J"
    end
    return value
end

for _, family in ipairs(NuclearFields) do
    local entities = data.raw[family.type]
    local base = entities and entities[family.base]
    local original = snapshot[family.base]
    if base and original then
        for index, field in ipairs(family.fields) do
            local old = toNumber(original[index], field.kind)
            local new = toNumber(getPath(base, field.path), field.kind)
            if old and new and old ~= new then
                for tier = 2, 10 do
                    local entity = entities[family.prefix .. string.format("%02d", tier)]
                    local parent = entity and getParent(entity, field.path)
                    local key = field.path[#field.path]
                    local current = parent and toNumber(parent[key], field.kind)
                    if current then
                        if field.kind == "temperature" then
                            parent[key] = current + (new - old)
                        elseif old ~= 0 then
                            parent[key] = fromNumber(current * new / old, field.kind)
                        end
                    end
                end
            end
        end
    end
end
