-- Dimensional Engineering Yeters mod
-- Pauses item spoilage on the Yeters surface only.
--
-- There is no native per-surface property to stop spoilage in Factorio, so this
-- script sweeps the inventories on Yeters over and over and gives every
-- spoilable stack back the life it lost since it was last touched. Partial spoil
-- progress is preserved (the items are paused, not reset to fresh).
--
-- Scope: container/logistic inventories, crafting machines, labs, landing pads,
-- agricultural towers, the player character and vehicles. Items in transit on
-- belts or held by inserters are intentionally not covered.
--
-- Each entity remembers when it was last visited, and its stacks are given the
-- time that has really passed since then, so an untouched stack never changes. A
-- stack moved to another container can win or lose the time between the visits to
-- both: always less than one sweep, and as often in one direction as in the other.

local SURFACE_NAME = "yeters"

-- The work of each tick is limited, so a bigger base takes longer to sweep
-- instead of costing more per tick. One unit of work is about one inventory slot
-- (0.6 microseconds).
--
-- A small base is swept in a few ticks in a row at MIN_WORK_PER_TICK, once every
-- MIN_SWEEP_TICKS: the closer the visits to two containers, the less a stack moved
-- between them can win or lose. A bigger one is spread over SPREAD_TICKS until
-- MAX_WORK_PER_TICK is reached.
local MIN_SWEEP_TICKS = 30
local SPREAD_TICKS = 60
local MIN_WORK_PER_TICK = 400
local MAX_WORK_PER_TICK = 1000

local STATE_VERSION = 2

-- Inventory indices that exist on each entity type and can hold spoilable items.
-- Many defines.inventory entries share the same number (fuel, chest,
-- character_main and cargo_wagon are all 1), so each index is listed only once.
local INVENTORIES = {}
for entity_type, indices in pairs({
    ["container"] = { defines.inventory.chest },
    ["logistic-container"] = { defines.inventory.chest, defines.inventory.logistic_container_trash },
    ["assembling-machine"] = {
        defines.inventory.fuel,
        defines.inventory.crafter_input,
        defines.inventory.crafter_output,
        defines.inventory.assembling_machine_dump,
        defines.inventory.crafter_trash
    },
    ["furnace"] = {
        defines.inventory.fuel,
        defines.inventory.crafter_input,
        defines.inventory.crafter_output,
        defines.inventory.assembling_machine_dump,
        defines.inventory.crafter_trash
    },
    ["character"] = {
        defines.inventory.character_main,
        defines.inventory.character_guns,
        defines.inventory.character_trash
    },
    ["car"] = { defines.inventory.fuel, defines.inventory.car_trunk, defines.inventory.car_ammo },
    ["spider-vehicle"] = { defines.inventory.spider_trunk, defines.inventory.spider_ammo },
    ["cargo-wagon"] = { defines.inventory.cargo_wagon },
    ["cargo-landing-pad"] = {
        defines.inventory.cargo_landing_pad_main,
        defines.inventory.cargo_landing_pad_trash
    },
    ["agricultural-tower"] = {
        defines.inventory.agricultural_tower_input,
        defines.inventory.agricultural_tower_output
    },
    ["lab"] = {
        defines.inventory.lab_input,
        defines.inventory.lab_modules,
        defines.inventory.lab_trash
    }
}) do
    INVENTORIES[entity_type] = indices
end

local TARGET_TYPES = {}
local TYPE_FILTERS = {}
for entity_type in pairs(INVENTORIES) do
    TARGET_TYPES[#TARGET_TYPES + 1] = entity_type
end
table.sort(TARGET_TYPES)
for _, entity_type in ipairs(TARGET_TYPES) do
    TYPE_FILTERS[#TYPE_FILTERS + 1] = { filter = "type", type = entity_type }
end

local floor, ceil, min, max = math.floor, math.ceil, math.min, math.max

-- Item prototypes that spoil, false for the ones that do not. Prototypes never
-- change during a game, so this cache can stay out of storage. Their life can
-- change (spoil_time_modifier), so it is always asked for.
local spoilables = {}

local function get_spoilable(name)
    local prototype = spoilables[name]
    if prototype == nil then
        prototype = prototypes.item[name]
        prototype = prototype.get_spoil_ticks() > 0 and prototype or false
        spoilables[name] = prototype
    end
    return prototype
end

-- Life of a fresh item, for the spoilable item in the inventory that lasts the
-- least. Nil if nothing in it spoils.
local function shortest_full_life(inventory)
    local shortest
    for _, item in pairs(inventory.get_contents()) do
        local prototype = get_spoilable(item.name)
        if prototype then
            local life = prototype.get_spoil_ticks(item.quality)
            if life > 0 and (not shortest or life < shortest) then
                shortest = life
            end
        end
    end
    return shortest
end

-- The whole state lives in storage. Nothing that changes which stacks are pushed
-- may be kept in a file-local variable: a client joining a multiplayer game
-- starts with empty locals and would push different stacks (desync).
--
--   entities, units, visited   parallel arrays: entity, unit number, tick of the
--                              last visit
--   known                      set of the unit numbers in the list
--   cursor, inventory, slot    where the sweep resumes
--   visit_start                tick the visit to the current entity started
--   sweep_start, sweep_ticks   start of this sweep, duration of the previous one
--   work, budget               work done in this sweep, work allowed per tick
--   chunks                     iterator of the background search

local function register(state, entity, tick)
    local unit = entity.unit_number
    if not unit or state.known[unit] then
        return
    end
    local index = #state.entities + 1
    state.entities[index] = entity
    state.units[index] = unit
    state.visited[index] = tick
    state.known[unit] = true
end

-- The last entity takes the place of the removed one, so the list has no holes.
local function unregister(state, index)
    local entities, units, visited = state.entities, state.units, state.visited
    local last = #entities
    state.known[units[index]] = nil
    entities[index], units[index], visited[index] = entities[last], units[last], visited[last]
    entities[last], units[last], visited[last] = nil, nil, nil
end

-- The only search of the whole surface: when the planet appears, or on the first
-- tick of a save made before the list was kept up to date with events.
local function create_state(surface, tick)
    local state = {
        version = STATE_VERSION,
        surface_index = surface.index,
        entities = {},
        units = {},
        visited = {},
        known = {},
        cursor = 1,
        inventory = 1,
        slot = 1,
        sweep_start = tick,
        sweep_ticks = SPREAD_TICKS,
        work = 0,
        budget = MAX_WORK_PER_TICK
    }
    for _, entity in pairs(surface.find_entities_filtered({ type = TARGET_TYPES })) do
        register(state, entity, tick)
    end
    storage.yeters = state
    return state
end

-- Background search, one chunk per tick, for entities that other mods create or
-- move without raising an event.
local function search_next_chunk(state, surface, tick)
    local chunks = state.chunks
    local chunk = chunks and chunks.valid and chunks()
    if not chunk then
        state.chunks = surface.get_chunks()
        return
    end
    for _, entity in pairs(surface.find_entities_filtered({ type = TARGET_TYPES, area = chunk.area })) do
        register(state, entity, tick)
    end
end

-- Characters come and go without build events (landing, respawning, joining).
local function register_characters(state, tick)
    for _, player in pairs(game.connected_players) do
        local character = player.character
        if character and character.valid and character.surface_index == state.surface_index then
            register(state, character, tick)
        end
    end
end

-- Give the stacks of an inventory, from `slot` on and up to `budget` slots, `push`
-- more ticks of life. Returns the slot to resume from (nil when done) and the work.
local function pause_inventory(inventory, slot, budget, tick, push, least_life)
    local size = #inventory
    if slot > size or inventory.is_empty() then
        return nil, 1
    end
    local work = 2 + floor(size / 200)
    local shortest = shortest_full_life(inventory)
    if not shortest then
        return nil, work
    end

    local stop = min(size, slot + max(budget - work, 1) - 1)
    local stacks_left = slot == 1 and size - inventory.count_empty_stacks(true, true) or size
    for i = slot, stop do
        local stack = inventory[i]
        if stack.valid_for_read then
            local spoil_tick = stack.spoil_tick
            if spoil_tick ~= 0 then
                local life = max(spoil_tick + push - tick, least_life)
                -- The game raises an error if a stack is given more life than a
                -- fresh one has, and an item made since the last visit is
                -- younger than the push.
                if life > shortest then
                    life = min(life, get_spoilable(stack.name).get_spoil_ticks(stack.quality))
                end
                stack.spoil_tick = tick + life
            end
            stacks_left = stacks_left - 1
            if stacks_left == 0 then
                return nil, work + i - slot + 1
            end
        end
    end
    return stop < size and stop + 1 or nil, work + stop - slot + 1
end

-- Continue the sweep for one tick's worth of work.
local function sweep(state, tick)
    local entities = state.entities
    local budget = state.budget
    local work = 0
    while work < budget do
        local index = state.cursor
        local entity = entities[index]
        if not entity then
            break
        end
        work = work + 1
        if not entity.valid or entity.surface_index ~= state.surface_index then
            unregister(state, index)
            state.inventory, state.slot = 1, 1
        else
            if state.inventory == 1 and state.slot == 1 then
                state.visit_start = tick
            end
            -- Counted from the start of both visits, so it is the same for every
            -- slot even if an inventory takes more than one tick.
            local push = state.visit_start - state.visited[index]
            -- Enough life to reach the next visit, also after moving to a
            -- container that has just been visited. A stack about to spoil is held
            -- here instead of being lost between two visits.
            local least_life = 2 * max(state.sweep_ticks, tick - state.sweep_start) + SPREAD_TICKS
            local indices = INVENTORIES[entity.type]
            while state.inventory <= #indices and work < budget do
                local inventory = entity.get_inventory(indices[state.inventory])
                local next_slot, inventory_work = nil, 0
                if inventory then
                    next_slot, inventory_work =
                        pause_inventory(inventory, state.slot, budget - work, tick, push, least_life)
                end
                work = work + inventory_work + 1
                state.slot = next_slot or 1
                if not next_slot then
                    state.inventory = state.inventory + 1
                end
            end
            if state.inventory > #indices then
                state.visited[index] = state.visit_start
                state.cursor = index + 1
                state.inventory, state.slot = 1, 1
            end
        end
    end
    state.work = state.work + work
end

script.on_event(defines.events.on_tick, function(event)
    local surface = game.surfaces[SURFACE_NAME]
    if not surface then
        return
    end

    local tick = event.tick
    local state = storage.yeters
    if not state or state.version ~= STATE_VERSION or state.surface_index ~= surface.index then
        state = create_state(surface, tick)
    end

    search_next_chunk(state, surface, tick)

    if state.cursor > #state.entities then
        local elapsed = tick - state.sweep_start
        if elapsed < MIN_SWEEP_TICKS then
            return
        end
        state.sweep_ticks = elapsed
        state.sweep_start = tick
        state.budget = min(max(ceil(state.work / SPREAD_TICKS), MIN_WORK_PER_TICK), MAX_WORK_PER_TICK)
        state.work = 0
        state.cursor = 1
        register_characters(state, tick)
    end

    sweep(state, tick)
end)

local function on_entity_added(event)
    local state = storage.yeters
    if not state or state.version ~= STATE_VERSION then
        return
    end
    local entity = event.entity or event.destination
    if entity.valid and entity.surface_index == state.surface_index and INVENTORIES[entity.type] then
        register(state, entity, event.tick)
    end
end

-- Removed entities need no event: the sweep drops them when it finds them invalid.
for _, name in pairs({
    "on_built_entity",
    "on_robot_built_entity",
    "on_entity_cloned",
    "script_raised_built",
    "script_raised_revive",
    "script_raised_teleported"
}) do
    script.on_event(defines.events[name], on_entity_added, TYPE_FILTERS)
end
