-- "Vanilla tier icons" startup setting: many tiers use a fully recolored icon
-- (item, recipe, technology and the entity's own icon). This swaps that icon
-- for the base game icon of the same thing plus the tier number badge. Placed
-- entities keep their tier art: only icons change.
--
-- The base game icons come from prototypes/vanilla-icons-snapshot.lua, taken
-- in data.lua before any module repaints them. A prototype is touched only
-- when its first icon layer is Dimensional Engineering art and its vanilla
-- counterpart can be found; anything else is left as it is.

local iconTierBadge = require("__dimensional-engineering-core__.lib.icon-tier-badge")

local snapshot = DimensionalEngineeringVanillaIcons
if not snapshot then
    return
end

local MOD_ICON_PATTERN = "^__dimensional%-engineering%-[%w%-]+__/"
local NAME_PATTERN = "^dimensional%-engineering%-(.+)%-(%d+)$"
local MAX_BADGE_TIER = 10

-- Families whose name differs from the base game prototype they build on.
-- Families with no base game counterpart (mashers, sniper turrets, roboport
-- variants, long undergrounds...) keep their own icon.
local BASE_ALIASES = {
    ["lamp"] = "small-lamp",
    ["assembling-machine"] = "assembling-machine-3",
    ["tesla-turret-sa"] = "tesla-turret",
    ["fusion-reactor-building"] = "fusion-reactor"
}

local itemTypes = {}
for typeName in pairs(defines.prototypes.item) do
    itemTypes[typeName] = true
end

local function isModIcon(path)
    return type(path) == "string" and path:find(MOD_ICON_PATTERN) ~= nil
end

local function isBadge(path)
    return type(path) == "string" and path:find("/tier%-badges/", 1, false) ~= nil
end

local function firstIconPath(prototype)
    if prototype.icons and prototype.icons[1] then
        return prototype.icons[1].icon
    end
    return prototype.icon
end

local function tierFromIconPath(iconPath)
    -- Long undergrounds put the length last: ".../underground-belt-icon-04-30.png"
    return tonumber(iconPath:match("%-(%d+)%-%d+%.png$") or iconPath:match("%-(%d+)%.png$"))
end

-- The icon file without its tier number: every tier of a family shares it
-- (".../transport-belt-icon-04.png" -> ".../transport-belt-icon.png").
local function iconStem(iconPath)
    if iconPath:find("%-%d+%-%d+%.png$") then
        return (iconPath:gsub("%-%d+(%-%d+)%.png$", "%1.png"))
    end
    return (iconPath:gsub("%-%d+%.png$", ".png"))
end

local function isTierIcon(iconPath)
    return isModIcon(iconPath) and not isBadge(iconPath)
end

-- Base game prototypes repainted in place (tiers 1-3, or 1-4 with Space Age)
-- by icon family, keeping the highest tier: a new tier above them shows the
-- icon of the last vanilla tier (express belt, speed module 3...).
local lastVanillaTier = {}
for typeName in pairs(itemTypes) do
    for name, prototype in pairs(data.raw[typeName] or {}) do
        local iconPath = firstIconPath(prototype)
        if isTierIcon(iconPath) and not name:find(NAME_PATTERN) then
            local tier = tierFromIconPath(iconPath)
            local stem = iconStem(iconPath)
            if tier and (not lastVanillaTier[stem] or lastVanillaTier[stem].tier < tier) then
                lastVanillaTier[stem] = { tier = tier, name = name }
            end
        end
    end
end

-- Tier from the prototype name (dimensional-engineering-<base>-<NN>) or, for a
-- base game prototype repainted in place, from the icon file name.
local function resolveBaseAndTier(name, iconPath)
    local base, tier = name:match(NAME_PATTERN)
    if base then
        local lastVanilla = lastVanillaTier[iconStem(iconPath)]
        if lastVanilla then
            return lastVanilla.name, tonumber(tier)
        end
        return BASE_ALIASES[base] or base, tonumber(tier)
    end

    return name, tierFromIconPath(iconPath)
end

local function findItemIcons(name)
    for typeName in pairs(itemTypes) do
        local entry = snapshot[typeName] and snapshot[typeName][name]
        if entry then
            return entry.icons
        end
    end
    return nil
end

-- Technologies keep showing the item icon, as they do today; everything else
-- prefers its own vanilla prototype.
local function findVanillaIcons(typeName, base)
    local sameType = snapshot[typeName] and snapshot[typeName][base]
    if typeName == "technology" then
        return findItemIcons(base) or (sameType and sameType.icons)
    end
    return (sameType and sameType.icons) or findItemIcons(base)
end

local function usesModArt(icons)
    for _, layer in ipairs(icons) do
        if isModIcon(layer.icon) then
            return true
        end
    end
    return false
end

local skipped = {}
local changed = 0

for typeName, prototypes in pairs(data.raw) do
    for name, prototype in pairs(prototypes) do
        local iconPath = type(prototype) == "table" and firstIconPath(prototype)
        if isTierIcon(iconPath) then
            local base, tier = resolveBaseAndTier(name, iconPath)
            local vanillaIcons = tier and tier >= 1 and tier <= MAX_BADGE_TIER and findVanillaIcons(typeName, base)

            if vanillaIcons and not usesModArt(vanillaIcons) then
                local icons = iconTierBadge.buildTieredIconsFromIcons(vanillaIcons, tier)

                -- Keep extra layers that are not Dimensional Engineering art
                if prototype.icons then
                    for index = 2, #prototype.icons do
                        local layer = prototype.icons[index]
                        if not isModIcon(layer.icon) then
                            table.insert(icons, table.deepcopy(layer))
                        end
                    end
                end

                prototype.icon = nil
                prototype.icon_size = nil
                prototype.icons = icons
                changed = changed + 1
            else
                table.insert(skipped, typeName .. "/" .. name)
            end
        end
    end
end

table.sort(skipped)
log("dimensional-engineering-core: vanilla tier icons applied to " .. changed .. " prototypes; kept "
    .. #skipped .. " without a vanilla counterpart: " .. table.concat(skipped, ", "))
