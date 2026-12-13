-- This mod is now an empty bridge to its Dimensional Engineering replacement.
-- Remove what the old version left in the save so nothing is duplicated.
local function clean_up()
    rendering.clear(script.mod_name)
    for _, player in pairs(game.players) do
        local gui = player.gui
        for _, root in pairs({ gui.top, gui.left, gui.center, gui.screen, gui.relative, gui.goal }) do
            for _, child in pairs(root.children) do
                if child.valid and child.get_mod() == script.mod_name then
                    child.destroy()
                end
            end
        end
    end
    for key in pairs(storage) do
        storage[key] = nil
    end
end

script.on_init(clean_up)
script.on_configuration_changed(clean_up)
