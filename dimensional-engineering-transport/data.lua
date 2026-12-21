-- Pipe Ground 30
require("prototypes.pipe-ground-1-30")

-- Pipe Ground 50
require("prototypes.pipe-ground-1-50")

-- Pipe Ground 30/50 casting (Space Age foundry)
require("prototypes.casting-pipe-ground")

-- Transport belt
require("prototypes.gen-transport-belt")
require("prototypes.loader-graphics")

-- Inserters
require("prototypes.gen-inserter")

--small pump
require("prototypes.gen-pump")

--Changes
require("prototypes.changes")

-- Insertadores de pila: solo si existe el "stack-inserter" vanilla que amplia el
-- generador. Lo trae Space Age o, sin el DLC, el mod stack-inserters.
if data.raw["inserter"]["stack-inserter"] then
    require("prototypes.gen-stack-inserter")
end
