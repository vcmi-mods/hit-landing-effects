local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

-- The actual tower is core:arrowTower, not the creature drawn in the turret.
-- These profiles follow the unmodified core faction siege.shooter settings.
local towerProfiles = {
    ["core:tower"] = {animation = "hle/burst07"},
    ["core:inferno"] = {animation = "hle/burst12", sound = "PHOEKILL"},
    ["core:necropolis"] = {animation = "hle/burst17", sound = "DEATHCLS"},
    ["core:conflux"] = {animation = "hle/burst31"}
}

-- Only confirmed hits; no RNG, additional damage, spell casts or state changes.
function Script:onAfterAttack(server, battle, unit, other, payload)
    if not payload then return end
    local animation, sound
    if payload.ranged then
        if unit:hasBonuses({type = "SPELL_LIKE_ATTACK"}) then return end
        if self.siegeTower then
            if not unit:isTurret() then return end
            local town = battle:getDefendedTown()
            if not town then return end
            local faction = town:getFaction()
            if not faction then return end
            local profile = towerProfiles[faction:getJsonKey()]
            if not profile then return end
            animation, sound = profile.animation, profile.sound
        else
            animation, sound = self.rangedAnimation, self.rangedSound
        end
    elseif not self.siegeTower then
        animation, sound = self.meleeAnimation, self.meleeSound
    end
    if not animation or animation == "" then return end

    local targets, seen = {}, {}
    for _, hit in ipairs(payload.targets or {}) do
        if hit.unit and (hit.damage or 0) > 0 then
            local id = hit.unit:unitID()
            if not seen[id] then
                seen[id] = true
                -- A hex fallback is useful if a killed unit disappears before playback.
                targets[#targets + 1] = {unit = hit.unit, hex = hit.unit:getPosition()}
            end
        end
    end
    if #targets == 0 then return end
    server:showBattleAnimation(battle, targets, animation, sound or "", 1.0, false)
end

return Script
