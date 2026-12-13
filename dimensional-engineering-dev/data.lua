-- Dimensional Engineering Development Tools
-- Data stage debugging

-- Register sprite for GUI button
data:extend({
    {
        type = "sprite",
        name = "dimensional-engineering-dev-icon",
        filename = "__dimensional-engineering-dev__/thumbnail.png",
        size = 100,
        scale = 0.36,  -- Scale down 100px thumbnail to ~36px for GUI button
        flags = {"gui-icon"}
    }
})

local DevTools = require("lib.dev-tools")

log("================================================================================")
log("[dimensional-engineering-dev] Development Tools Loaded - Data Stage")
log("================================================================================")

-- Report all spawners in the game
DevTools.reportSpawners()

-- Report all unit types
DevTools.reportUnits()

-- Report all damage types
DevTools.reportDamageTypes()

-- Report autoplace controls for enemies
DevTools.reportAutoplaceControls()

log("================================================================================")
log("[dimensional-engineering-dev] Data Stage Report Complete")
log("================================================================================")
