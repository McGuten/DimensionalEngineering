local sort = require("prototypes.sort-prototype")

-- Loaders
sort("item", "transport-belt-loader", "transport-dead-loader", "a")
sort("item", "fast-transport-belt-loader", "transport-dead-loader", "b")
sort("item", "express-transport-belt-loader", "transport-dead-loader", "c")

sort("recipe", "transport-belt-loader", "transport-dead-loader", "a")
sort("recipe", "fast-transport-belt-loader", "transport-dead-loader", "b")
sort("recipe", "express-transport-belt-loader", "transport-dead-loader", "c")

-- Beltbox
sort("item", "transport-belt-beltbox", "transport-dead-beltbox", "a")
sort("item", "fast-transport-belt-beltbox", "transport-dead-beltbox", "b")
sort("item", "express-transport-belt-beltbox", "transport-dead-beltbox", "c")

sort("recipe", "transport-belt-beltbox", "transport-dead-beltbox", "a")
sort("recipe", "fast-transport-belt-beltbox", "transport-dead-beltbox", "b")
sort("recipe", "express-transport-belt-beltbox", "transport-dead-beltbox", "c")

--Space age
if mods["space-age"] then
    sort("item", "turbo-transport-belt-loader", "transport-turbo-belt", "d")
    sort("recipe", "turbo-transport-belt-loader", "transport-turbo-belt", "d")

    sort("item", "turbo-transport-belt-beltbox", "transport-turbo-belt", "d")
    sort("recipe", "turbo-transport-belt-beltbox", "transport-turbo-belt", "d")
end
