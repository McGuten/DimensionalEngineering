data:extend({
    -- Al arrastrar una cinta, colocar el subterraneo de 50 casillas de su tier
    -- en vez del normal (#144).
    {
        type = "bool-setting",
        name = "dimensional-engineering-belt-drag-long-underground",
        order = "a",
        setting_type = "startup",
        default_value = false
    }
})
