local TierColors = require("__dimensional-engineering-core__.lib.tier-colors")
local TierMarkerConfig = require("__dimensional-engineering-core__.lib.tier-marker-config")
local InfiniteOres = require("__dimensional-engineering-core__.lib.infinite-ores")

-- Bump when the drawing code changes the look of a marker (layouts, scale,
-- number of objects), so existing saves redraw theirs once.
local TIER_OVERLAY_SCHEMA_VERSION = 4
local ENTITY_TIER_OVERLAY_SCALE = 1.25

local tierOverlayTypeFilters = TierMarkerConfig.runtime_type_filters

local function isStartupSettingOn(name)
    return settings.startup[name] == nil or settings.startup[name].value
end

-- Startup settings are fixed for the whole session and equal for every player.
local markersEnabled = isStartupSettingOn("dimensional-engineering-entity-tier-overlay")
local markersHaveBackground = isStartupSettingOn("dimensional-engineering-entity-tier-overlay-black-background")
local OBJECTS_PER_MARKER = markersHaveBackground and 3 or 2

-- Everything that changes the look of all the markers at once.
local function buildMarkerLook()
    if not markersEnabled then
        return "off"
    end

    local parts = { TIER_OVERLAY_SCHEMA_VERSION, markersHaveBackground and "background" or "plain" }
    for _, color in ipairs(TierColors) do
        parts[#parts + 1] = string.format("%g,%g,%g,%g", color.r, color.g, color.b, color.a)
    end
    return table.concat(parts, "|")
end

local markerLook = buildMarkerLook()

-- Entity name -> tier. Prototypes and active mods are fixed for the whole
-- session, so it is resolved once, the first time it is needed.
local entityTiers

local function getEntityTiers()
    entityTiers = entityTiers or TierMarkerConfig.get_entity_tiers(prototypes, script.active_mods)
    return entityTiers
end

local FIXED_LAYOUTS = {
    ["artillery-wagon"] = {
        background_center = { -1.14, 0.56 },
        background_half_height = 0.15,
        background_half_width = 0.16,
        background_extra_width_per_digit = 0.08,
        shadow_offset = { -1.12, 0.57 },
        text_offset = { -1.15, 0.54 },
        text_scale = 1.45
    },
    ["container"] = {
        background_center = { -0.29, 0.29 },
        background_half_height = 0.11,
        background_half_width = 0.10,
        background_extra_width_per_digit = 0.055,
        shadow_offset = { -0.28, 0.30 },
        text_offset = { -0.30, 0.28 },
        text_scale = 0.95
    },
    ["land-mine"] = {
        background_center = { -0.18, 0.18 },
        background_half_height = 0.09,
        background_half_width = 0.09,
        background_extra_width_per_digit = 0.05,
        shadow_offset = { -0.17, 0.19 },
        text_offset = { -0.19, 0.17 },
        text_scale = 0.82
    },
    ["ammo-turret"] = {
        background_center = { -0.73, 0.74 },
        background_half_height = 0.12,
        background_half_width = 0.12,
        background_extra_width_per_digit = 0.06,
        shadow_offset = { -0.72, 0.75 },
        text_offset = { -0.75, 0.73 },
        text_scale = 1.12
    },
    ["car"] = {
        background_center = { -0.82, 0.62 },
        background_half_height = 0.13,
        background_half_width = 0.13,
        background_extra_width_per_digit = 0.065,
        shadow_offset = { -0.81, 0.63 },
        text_offset = { -0.84, 0.61 },
        text_scale = 1.18
    },
    ["spider-vehicle"] = {
        background_center = { -1.18, 1.03 },
        background_half_height = 0.14,
        background_half_width = 0.14,
        background_extra_width_per_digit = 0.07,
        shadow_offset = { -1.17, 1.04 },
        text_offset = { -1.20, 1.01 },
        text_scale = 1.28
    },
    ["cargo-landing-pad"] = {
        background_center = { -1.28, 1.12 },
        background_half_height = 0.16,
        background_half_width = 0.16,
        background_extra_width_per_digit = 0.08,
        shadow_offset = { -1.27, 1.13 },
        text_offset = { -1.30, 1.10 },
        text_scale = 1.42
    }
}
FIXED_LAYOUTS["logistic-container"] = FIXED_LAYOUTS["container"]
FIXED_LAYOUTS["heat-pipe"] = FIXED_LAYOUTS["land-mine"]
FIXED_LAYOUTS["electric-turret"] = FIXED_LAYOUTS["ammo-turret"]

-- Default: derive the layout from the selection box so the marker lands
-- inside the sprite for any footprint (1x1 up to 9x9 silos or rolling
-- stock) instead of assuming a ~3x3 machine.
local function getLayoutFromSelectionBox(box)
    local halfWidth = math.max((box.right_bottom.x - box.left_top.x) / 2, 0.5)
    local halfHeight = math.max((box.right_bottom.y - box.left_top.y) / 2, 0.5)
    local halfSize = math.min(halfWidth, halfHeight)
    local offsetX = -math.min(0.68 * halfWidth, 1.30)
    local offsetY = math.min(0.68 * halfHeight, 1.30)
    local textScale = math.min(0.82 + 0.63 * (halfSize - 0.5), 1.45)

    return {
        background_center = { offsetX, offsetY },
        background_half_height = 0.103 * textScale,
        background_half_width = 0.103 * textScale,
        background_extra_width_per_digit = 0.055 * textScale,
        shadow_offset = { offsetX + 0.01, offsetY + 0.01 },
        text_offset = { offsetX - 0.02, offsetY - 0.02 },
        text_scale = textScale
    }
end

-- Arguments of the draw calls of a marker. The entity, surface and force are
-- filled in just before drawing (see drawMarker).
local function buildMarkerDrawing(tier, layout)
    local tierText = tostring(tier)
    local textScale = layout.text_scale * ENTITY_TIER_OVERLAY_SCALE
    local halfHeight = layout.background_half_height * ENTITY_TIER_OVERLAY_SCALE
    local halfWidth = layout.background_half_width * ENTITY_TIER_OVERLAY_SCALE
        + math.max(#tierText - 1, 0) * (layout.background_extra_width_per_digit * ENTITY_TIER_OVERLAY_SCALE)
    local centerX, centerY = layout.background_center[1], layout.background_center[2]

    local function textArguments(offset, color)
        return {
            text = tierText,
            target = { offset = offset },
            color = color,
            scale = textScale,
            alignment = "center",
            vertical_alignment = "middle",
            scale_with_zoom = true
        }
    end

    return {
        background = markersHaveBackground and {
            color = { r = 0, g = 0, b = 0, a = 0.45 },
            filled = true,
            left_top = { offset = { centerX - halfWidth, centerY - halfHeight } },
            right_bottom = { offset = { centerX + halfWidth, centerY + halfHeight } }
        } or nil,
        shadow = textArguments(layout.shadow_offset, { r = 0, g = 0, b = 0, a = 0.85 }),
        text = textArguments(layout.text_offset, TierColors[tier] or TierColors[1])
    }
end

-- Entity name -> drawing, only for the types whose layout is the same for
-- every entity. The others depend on the direction the entity was built in.
local fixedDrawings = {}

local function getMarkerDrawing(entity, tier)
    local name = entity.name
    local drawing = fixedDrawings[name]
    if drawing then
        return drawing
    end

    local fixedLayout = FIXED_LAYOUTS[entity.type]
    if fixedLayout then
        drawing = buildMarkerDrawing(tier, fixedLayout)
        fixedDrawings[name] = drawing
        return drawing
    end

    return buildMarkerDrawing(tier, getLayoutFromSelectionBox(entity.selection_box))
end

-- Draws the marker and returns what is saved for it: the id of its last
-- object. Its objects are drawn in a row, so the other ids are the previous
-- ones; if they ever were not, the list of ids is saved instead.
local function drawMarker(entity, drawing)
    local surface = entity.surface_index
    local forces = { entity.force_index }
    local ids = {}

    local background = drawing.background
    if background then
        background.surface = surface
        background.forces = forces
        background.left_top.entity = entity
        background.right_bottom.entity = entity
        ids[1] = rendering.draw_rectangle(background).id
    end

    for _, arguments in ipairs({ drawing.shadow, drawing.text }) do
        arguments.surface = surface
        arguments.forces = forces
        arguments.target.entity = entity
        ids[#ids + 1] = rendering.draw_text(arguments).id
    end

    local lastId = ids[#ids]
    for index, id in ipairs(ids) do
        if id ~= lastId - #ids + index then
            return ids
        end
    end
    return lastId
end

local function getMarkerObject(marker, index)
    local id = type(marker) == "table" and marker[index] or marker - OBJECTS_PER_MARKER + index
    return rendering.get_object_by_id(id)
end

local function isMarkerComplete(marker)
    for index = 1, OBJECTS_PER_MARKER do
        if not getMarkerObject(marker, index) then
            return false
        end
    end
    return true
end

local function destroyMarker(marker)
    for index = 1, OBJECTS_PER_MARKER do
        local object = getMarkerObject(marker, index)
        if object then
            object.destroy()
        end
    end
end

local function createEntityTierOverlay(entity)
    local tier = getEntityTiers()[entity.name]
    local unitNumber = tier and entity.unit_number
    if not unitNumber then
        return
    end

    local markers = storage.entity_tier_markers
    local existing = markers[unitNumber]
    if existing then
        if isMarkerComplete(existing) then
            return
        end
        destroyMarker(existing)
    end

    markers[unitNumber] = drawMarker(entity, getMarkerDrawing(entity, tier))
    script.register_on_object_destroyed(entity)
end

local function markExistingEntities(names)
    -- An empty name list would match every entity.
    if #names == 0 then
        return
    end

    for _, surface in pairs(game.surfaces) do
        for _, entity in ipairs(surface.find_entities_filtered({ name = names })) do
            createEntityTierOverlay(entity)
        end
    end
end

-- What the marker of each entity name depends on, to compare it with what the
-- save was drawn with.
local function buildMarkerSignatures()
    local signatures = {}
    for name, tier in pairs(getEntityTiers()) do
        local prototype = prototypes.entity[name]
        if FIXED_LAYOUTS[prototype.type] then
            signatures[name] = tier .. "|" .. prototype.type
        else
            local box = prototype.selection_box
            signatures[name] = string.format("%d|%.3f,%.3f,%.3f,%.3f", tier,
                box.left_top.x, box.left_top.y, box.right_bottom.x, box.right_bottom.y)
        end
    end
    return signatures
end

-- Names that did not have a marker when the save was last drawn, or nil when
-- some existing marker may be outdated and everything has to be redrawn.
local function findNewMarkerNames(signatures)
    local drawn = storage.tier_marker_signatures
    if storage.tier_marker_look ~= markerLook or not drawn then
        return nil
    end

    for name in pairs(drawn) do
        if not signatures[name] then
            return nil
        end
    end

    local newNames = {}
    for name, signature in pairs(signatures) do
        if not drawn[name] then
            newNames[#newNames + 1] = name
        elseif drawn[name] ~= signature then
            return nil
        end
    end
    return newNames
end

local function clearMarkers()
    -- This mod draws nothing else.
    rendering.clear(script.mod_name)
    storage.entity_tier_markers = {}
    storage.tier_marker_signatures = nil

    -- Saved by schema 3 and older
    storage.entity_tier_overlays = nil
    storage.entity_tier_registrations = nil
    storage.tier_overlay_schema_version = nil
end

-- Brings the markers of the save up to date with the current mods and
-- settings, doing only the work that the changes require. `renamed` is the
-- old name -> new name dictionary of the entities changed by migrations.
local function updateEntityTierOverlays(renamed)
    if not markersEnabled then
        if storage.tier_marker_look ~= markerLook then
            clearMarkers()
            storage.tier_marker_look = markerLook
        end
        return
    end

    local signatures = buildMarkerSignatures()
    local names = findNewMarkerNames(signatures)
    if names then
        for _, name in pairs(renamed or {}) do
            if signatures[name] then
                names[#names + 1] = name
            end
        end
    else
        clearMarkers()
        names = {}
        for name in pairs(signatures) do
            names[#names + 1] = name
        end
    end

    storage.tier_marker_look = markerLook
    storage.tier_marker_signatures = signatures
    markExistingEntities(names)
end

local function onTierOverlayEntityBuilt(entity)
    if not markersEnabled or not (entity and entity.valid) then
        return
    end

    -- Normally on_configuration_changed has already done it.
    if storage.tier_marker_look ~= markerLook then
        updateEntityTierOverlays()
    end
    createEntityTierOverlay(entity)
end

-- The game destroys the drawings along with their entity.
local function onTierOverlayEntityDestroyed(event)
    local markers = storage.entity_tier_markers
    if markers and event.type == defines.target_type.entity then
        markers[event.useful_id] = nil
    end
end

local function markExistingPlayers()
    storage.start_items_given = storage.start_items_given or {}
    for _, player in pairs(game.players) do
        storage.start_items_given[player.index] = true
    end
end

script.on_init(function()
    -- Players already in the save when the mod is added are not new: a later
    -- cutscene must not hand them the starting items.
    markExistingPlayers()
    InfiniteOres.raisePoorTilesEverywhere()
    updateEntityTierOverlays()
end)

script.on_configuration_changed(function(changes)
    markExistingPlayers()
    InfiniteOres.raisePoorTilesEverywhere()
    updateEntityTierOverlays(changes.migrations.entity)
end)

-- Schema upgrades ride on a mod version bump, so on_configuration_changed
-- covers them. Never register handlers conditionally at runtime (e.g. an
-- on_tick that unregisters itself): a joining client re-runs control.lua and
-- ends up with a different handler set than the server, which Factorio
-- rejects in multiplayer.

-- With "Infinite ores", tiles generated below the minimum yield start at it.
script.on_event(defines.events.on_chunk_generated, function(event)
    InfiniteOres.raisePoorTiles(event.surface, event.area)
end)

script.on_event(defines.events.on_object_destroyed, onTierOverlayEntityDestroyed)

local function onEntityBuilt(event)
    onTierOverlayEntityBuilt(event.entity)
end

script.on_event(defines.events.on_built_entity, onEntityBuilt)
script.set_event_filter(defines.events.on_built_entity, tierOverlayTypeFilters)

script.on_event(defines.events.on_robot_built_entity, onEntityBuilt)
script.set_event_filter(defines.events.on_robot_built_entity, tierOverlayTypeFilters)

script.on_event(defines.events.script_raised_built, onEntityBuilt)
script.set_event_filter(defines.events.script_raised_built, tierOverlayTypeFilters)

script.on_event(defines.events.script_raised_revive, onEntityBuilt)
script.set_event_filter(defines.events.script_raised_revive, tierOverlayTypeFilters)

script.on_event(defines.events.on_space_platform_built_entity, onEntityBuilt)
script.set_event_filter(defines.events.on_space_platform_built_entity, tierOverlayTypeFilters)

-- Clones report the new entity as "destination"
script.on_event(defines.events.on_entity_cloned, function(event)
    onTierOverlayEntityBuilt(event.destination)
end)
script.set_event_filter(defines.events.on_entity_cloned, tierOverlayTypeFilters)

local setStartItems

script.on_event(
    defines.events.on_player_created,
    function(event)
        setStartItems(event)
    end
)
script.on_event(
    defines.events.on_cutscene_cancelled,
    function(event)
        setStartItems(event)
    end
)
script.on_event(
    defines.events.on_cutscene_finished,
    function(event)
        setStartItems(event)
    end
)

setStartItems = function(event)
    -- Called when a player is created and again when a cutscene ends, and with the
    -- intro cutscene both fire for the same player. Guard per player so the
    -- starting items, tech and equipment are granted exactly once.
    storage.start_items_given = storage.start_items_given or {}
    if storage.start_items_given[event.player_index] then
        return
    end

    local atStart = {}
    atStart["items"] = {}
    atStart["tech"] = {}
    atStart["equip"] = {}
    local player = game.get_player(event.player_index)
    if not player then
        return
    end

    -- During the crash site cutscene the player has no character yet, so nothing
    -- can be inserted. Wait for the cutscene to end instead of marking it done.
    if player.controller_type == defines.controllers.cutscene then
        return
    end

    storage.start_items_given[event.player_index] = true

    -- Insert only items whose prototype exists, so a missing or renamed item
    -- from another mod cannot crash the player spawn.
    local function giveItems(list)
        for _, item in pairs(list) do
            if prototypes.item[item[1]] then
                player.insert({ name = item[1], count = item[2] })
            end
        end
    end

    --Items
    if settings.startup["dimensional-engineering-item-start"].value == "Small amount" then
        atStart["items"] = {
            { "transport-belt",      200 },
            { "inserter",            50 },
            { "splitter",            20 },
            { "underground-belt",    20 },
            { "lab",                 1 },
            { "steam-engine",        20 },
            { "boiler",              10 },
            { "offshore-pump",       1 },
            { "burner-mining-drill", 5 },
            { "stone-furnace",       5 },
            { "coal",                50 }
        }
    elseif settings.startup["dimensional-engineering-item-start"].value == "Medium amount" then
        atStart["items"] = {
            { "transport-belt",        500 },
            { "inserter",              150 },
            { "splitter",              50 },
            { "underground-belt",      50 },
            { "small-electric-pole",   50 },
            { "electric-mining-drill", 20 },
            { "lab",                   1 },
            { "steam-engine",          20 },
            { "boiler",                10 },
            { "offshore-pump",         1 },
            { "stone-furnace",         10 },
            { "coal",                  100 },
            { "copper-plate",          100 },
            { "iron-plate",            100 },
            { "steel-plate",           50 }
        }
    elseif settings.startup["dimensional-engineering-item-start"].value == "Big amount" then
        atStart["items"] = {
            { "transport-belt",        1000 },
            { "inserter",              300 },
            { "splitter",              100 },
            { "underground-belt",      100 },
            { "medium-electric-pole",  100 },
            { "big-electric-pole",     50 },
            { "rail",                  1000 },
            { "locomotive",            5 },
            { "cargo-wagon",           10 },
            { "fluid-wagon",           10 },
            { "electric-mining-drill", 150 },
            { "lab",                   1 },
            { "steam-engine",          40 },
            { "boiler",                20 },
            { "offshore-pump",         2 },
            { "steel-furnace",         100 },
            { "coal",                  100 },
            { "copper-plate",          100 },
            { "iron-plate",            92 },
            { "steel-plate",           100 }
        }
    elseif settings.startup["dimensional-engineering-item-start"].value == "Huge amount" then
        atStart["items"] = {
            { "transport-belt",         1000 },
            { "inserter",               300 },
            { "splitter",               100 },
            { "underground-belt",       100 },
            { "medium-electric-pole",   100 },
            { "big-electric-pole",      50 },
            { "rail",                   1000 },
            { "locomotive",             5 },
            { "cargo-wagon",            10 },
            { "fluid-wagon",            10 },
            { "electric-mining-drill",  150 },
            { "roboport",               10 },
            { "passive-provider-chest", 50 },
            { "active-provider-chest",  50 },
            { "storage-chest",          50 },
            { "requester-chest",        50 },
            { "buffer-chest",           50 },
            { "construction-robot",     150 },
            { "logistic-robot",         150 },
            { "lab",                    1 },
            { "steam-engine",           40 },
            { "boiler",                 20 },
            { "offshore-pump",          2 },
            { "steel-furnace",          100 },
            { "coal",                   100 },
            { "copper-plate",           100 },
            { "iron-plate",             92 },
            { "steel-plate",            100 }
        }
    end
    giveItems(atStart["items"])

    atStart["items"] = {}
    --Tecnologies
    if settings.startup["dimensional-engineering-train-tech"].value then
        atStart["tech"] = {
            { "automation" },
            { "automation-2" },
            { "logistics" },
            { "logistics-2" },
            { "steel-processing" },
            { "engine" },
            { "fluid-handling" },
            { "railway" },
            { "automated-rail-transportation" },
            { "fluid-wagon" }
        }
    end

    if atStart["tech"] ~= nil then
        for _, tech in pairs(atStart["tech"]) do
            if player.force.technologies[tech[1]] then
                player.force.technologies[tech[1]].researched = true
            end
        end
    end

    atStart["tech"] = {}
    if settings.startup["dimensional-engineering-robot-tech"].value then
        atStart["tech"] = {
            { "fluid-handling" },
            { "oil-gathering" },
            { "oil-processing" },
            { "advanced-oil-processing" },
            { "lubricant" },
            { "plastics" },
                { "advanced-circuit" },
            { "sulfur-processing" },
            { "battery" },
            { "electronics" },
            { "engine" },
            { "electric-engine" },
            { "robotics" },
            { "logistic-robotics" },
            { "construction-robotics" },
            { "logistic-system" }
        }
    end

    if atStart["tech"] ~= nil then
        for _, tech in pairs(atStart["tech"]) do
            if player.force.technologies[tech[1]] then
                player.force.technologies[tech[1]].researched = true
            end
        end
    end

    --Equipment
    if settings.startup["dimensional-engineering-equip-start"].value == "Modular armor" then
        atStart["armor"] = "modular-armor"
        atStart["equip"] = {
            { "solar-panel-equipment",       15 },
            { "battery-equipment",           1 },
            { "personal-roboport-equipment", 2 }
        }
        atStart["items"] = {
            { "construction-robot", 20 },
        }
    elseif settings.startup["dimensional-engineering-equip-start"].value == "Power armor" then
        atStart["armor"] = "power-armor"
        atStart["equip"] = {
            { "fission-reactor-equipment",   1 },
            { "battery-equipment",           3 },
            { "personal-roboport-equipment", 5 }
        }
        atStart["items"] = {
            { "construction-robot",     50 },
            { "deconstruction-planner", 1 }
        }
    elseif settings.startup["dimensional-engineering-equip-start"].value == "Power armor MK2" then
        atStart["armor"] = "power-armor-mk2"
        atStart["equip"] = {
            { "fission-reactor-equipment",   2 },
            { "battery-equipment",           4 },
            { "exoskeleton-equipment",       2 },
            { "personal-roboport-equipment", 11 }
        }
        atStart["items"] = {
            { "construction-robot", 110 },
        }
    end

    giveItems(atStart["items"])

    -- Equip the starting armor and fill its equipment grid directly, so the
    -- player spawns ready to go instead of with loose equipment to drag in.
    -- Equipment that does not fit the grid falls back to the inventory so
    -- nothing is lost.
    if atStart["armor"] and prototypes.item[atStart["armor"]] then
        local armorInventory = player.get_inventory(defines.inventory.character_armor)
        local grid

        if armorInventory then
            armorInventory[1].set_stack({ name = atStart["armor"], count = 1 })
            grid = armorInventory[1].grid
        end

        for _, equip in pairs(atStart["equip"]) do
            if prototypes.equipment[equip[1]] then
                for _ = 1, equip[2] do
                    if not (grid and grid.put({ name = equip[1] })) then
                        player.insert({ name = equip[1], count = 1 })
                    end
                end
            end
        end
    end
end
