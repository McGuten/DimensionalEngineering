-- High resolution art for the loaders, with a dedicated sheet for the 1x1 one.
--
-- The core generator points every loader at loader-<tier>.png with 128 px frames.
-- Those files no longer exist: this file swaps them for the new sheets, which
-- have 256 px frames drawn at scale 0.5 (64 px per tile). Only loaders that use
-- our art are touched, so mods that bring their own loader graphics
-- (aai-loaders, vanilla-loaders-hd) keep theirs.
--
-- The 1x1 loaders also get their own icon.
--
-- Each sheet has 4 columns (north, east, south, west) and 2 rows: picking up
-- from the belt (arrows towards the container) and dropping onto the belt.

local OLD_SHEET = "^__dimensional%-engineering%-transport__/graphics/entities/loader/loader%-(%d%d)%.png$"
local NEW_SHEET = "__dimensional-engineering-transport__/graphics/entities/loader/loader-%s-%s.png"

local function set_sheet(sheet, size, tier, y)
    sheet.filename = string.format(NEW_SHEET, size, tier)
    sheet.width = 256
    sheet.height = 256
    sheet.scale = 0.5
    sheet.y = y
end

local ICON_1X1 = "__dimensional-engineering-transport__/graphics/icon/loader/loader-1x1-icon-%s.png"

-- The 1x1 loader gets its own icon (the core generator gives it the 2-tile one).
local function set_icon_1x1(name, tier)
    local icon = string.format(ICON_1X1, tier)
    for _, prototype in pairs({ data.raw["loader-1x1"][name], data.raw.item[name], data.raw.recipe[name] }) do
        if prototype and not prototype.icons then
            prototype.icon = icon
            prototype.icon_size = 64
        end
    end
end

local function update(loader_type, size)
    for _, loader in pairs(data.raw[loader_type] or {}) do
        local structure = loader.structure
        local sheet_in = structure and structure.direction_in and structure.direction_in.sheet
        local sheet_out = structure and structure.direction_out and structure.direction_out.sheet
        local tier = sheet_in and sheet_in.filename and string.match(sheet_in.filename, OLD_SHEET)
        if tier and sheet_out then
            set_sheet(sheet_in, size, tier, 0)
            set_sheet(sheet_out, size, tier, 256)
            if size == "1x1" then
                set_icon_1x1(loader.name, tier)
            end
        end
    end
end

update("loader", "2x1")
update("loader-1x1", "1x1")
