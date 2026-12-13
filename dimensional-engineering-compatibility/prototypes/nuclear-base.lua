-- Krastorio 2 y Dimensional Engineering Nuclear: valores de la central nuclear vanilla tal como
-- los vio dimensional-engineering-nuclear al generar sus tiers.
--
-- Los tiers de Dimensional Engineering copian la entidad vanilla en la fase data. K2 rebalancea esa
-- entidad despues, en data-updates, y los tiers se quedan con los valores
-- vanilla: el reactor MK2 acaba dando menos que el MK1 de K2. Para reescalarlos
-- en data-final-fixes (ver nuclear-rescale.lua) hace falta saber de que valor
-- partia cada tier, y eso solo se puede leer aqui, antes de que K2 lo cambie.
--
-- Este fichero lo carga data.lua: este mod depende de dimensional-engineering-nuclear, asi que la
-- vanilla esta igual que cuando se copio. Data, data-updates y
-- data-final-fixes comparten el mismo estado Lua, de ahi la global.

local NuclearFields = require("prototypes.nuclear-fields")

local function getPath(prototype, path)
    local value = prototype
    for _, key in ipairs(path) do
        if type(value) ~= "table" then
            return nil
        end
        value = value[key]
    end
    return value
end

FiveDimCompatNuclearBase = {}

for _, family in ipairs(NuclearFields) do
    local base = data.raw[family.type] and data.raw[family.type][family.base]
    if base then
        local values = {}
        for index, field in ipairs(family.fields) do
            values[index] = getPath(base, field.path)
        end
        FiveDimCompatNuclearBase[family.base] = values
    end
end
