data:extend({
    -- Where the soils of Gleba can be made: Gleba and Yeters.
    {
        type = "surface-property",
        name = "dimensional-engineering-agriculture",
        default_value = 0
    },
    -- Where agricultural towers can be built: everywhere the game already allows
    -- them, plus Yeters. planting.lua sets it to 0 on the planets it does not.
    {
        type = "surface-property",
        name = "dimensional-engineering-agricultural-tower",
        default_value = 1
    }
})
