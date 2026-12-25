-------------------------------------------------------------------------------
-- Rolling stock braking scaling
--
-- Train deceleration is roughly braking_force / weight. Tiered rolling stock
-- gets heavier and faster, so a fixed braking_force makes higher tiers brake
-- worse while needing far more distance to stop, and automatic trains never
-- reach top speed between stations.
--
-- Scaling braking_force by (weight ratio * speed ratio) against the vanilla
-- prototype keeps the stopping *time* from top speed equal to vanilla on every
-- tier: deceleration grows with speed, stopping distance grows linearly with
-- speed instead of quadratically.
-------------------------------------------------------------------------------

local Braking = {}

local function roundToDecimals(value, decimals)
    local factor = 10 ^ decimals
    return math.floor((value * factor) + 0.5) / factor
end

-- @param vanilla: the untouched vanilla prototype the tier was copied from
-- @param entity: the tiered prototype, with weight and max_speed already set
-- @param baseSpeed: speed the tier curve starts from, for wagons (vanilla ones have
--   no max_speed of their own)
function Braking.scaleBrakingForce(vanilla, entity, baseSpeed)
    local vanillaSpeed = vanilla.max_speed or baseSpeed
    if not (vanilla.braking_force and vanilla.weight and vanillaSpeed) then
        return
    end

    local weightRatio = entity.weight / vanilla.weight
    local speedRatio = entity.max_speed / vanillaSpeed

    entity.braking_force = roundToDecimals(vanilla.braking_force * weightRatio * speedRatio, 2)
end

return Braking
