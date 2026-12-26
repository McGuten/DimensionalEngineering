-- Los laboratorios y biolabs por tier aceptan los mismos packs de ciencia que el vanilla.
--
-- Cada tier es una copia hecha en la fase data, y con Space Age el laboratorio
-- lleva ademas la lista fija de packs del juego. Un mod que anade despues su pack
-- al laboratorio vanilla no llega a las copias, y su ciencia no se podria
-- investigar en ellas. Es una union: no se quita nada de lo que ya acepta el tier.

local TIER_PREFIXES = {
    ["lab"] = "dimensional-engineering-lab-",
    ["biolab"] = "dimensional-engineering-biolab-"
}

for baseName, prefix in pairs(TIER_PREFIXES) do
    local base = data.raw["lab"][baseName]
    if base and base.inputs then
        for name, tier in pairs(data.raw["lab"]) do
            if string.sub(name, 1, #prefix) == prefix then
                tier.inputs = tier.inputs or {}
                local present = {}
                for _, input in ipairs(tier.inputs) do
                    present[input] = true
                end
                for _, input in ipairs(base.inputs) do
                    if not present[input] then
                        present[input] = true
                        table.insert(tier.inputs, input)
                    end
                end
            end
        end
    end
end
