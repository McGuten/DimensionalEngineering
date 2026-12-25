local sort = require("prototypes.sort-prototype")

-- Storehouse
sort("item", "storehouse-basic", "store-solid", "g")
sort("item", "storehouse-passive-provider", "logistic-pasive", "e")
sort("item", "storehouse-storage", "logistic-storage", "e")
sort("item", "storehouse-active-provider", "logistic-active", "e")
sort("item", "storehouse-requester", "logistic-requester", "e")
sort("item", "storehouse-buffer", "logistic-buffer", "e")

-- Warehouse
sort("item", "warehouse-basic", "store-solid", "h")
sort("item", "warehouse-passive-provider", "logistic-pasive", "f")
sort("item", "warehouse-storage", "logistic-storage", "f")
sort("item", "warehouse-active-provider", "logistic-active", "f")
sort("item", "warehouse-requester", "logistic-requester", "f")
sort("item", "warehouse-buffer", "logistic-buffer", "f")
