-- Item group (crafting tab) icons built from vanilla item icons: one large item
-- at the back and two smaller ones in front. Layers reference __base__ directly,
-- so no game art is copied into the mod.

local function layer(path, scale, shift)
    return {
        icon = "__base__/graphics/icons/" .. path .. ".png",
        icon_size = 64,
        scale = scale,
        shift = shift
    }
end

return function(main, left, right)
    return {
        layer(main, 0.75, { 0, -6 }),
        layer(left, 0.45, { -17, 15 }),
        layer(right, 0.45, { 17, 15 })
    }
end
