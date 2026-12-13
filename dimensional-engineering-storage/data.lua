-- Changes
require("prototypes.changes")

-- Storage tank
require("prototypes.gen-storage-tank")

-- Storage tank multi connection
require("prototypes.gen-storage-tank-multi")

-- Steel chests
require("prototypes.gen-steel-chest")

-- Logistic chests (only if dimensional-engineering-logistics is installed)
if mods["dimensional-engineering-logistics"] then
    require("prototypes.gen-logistic-chest")
end