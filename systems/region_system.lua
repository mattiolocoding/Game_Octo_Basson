-- systems/region_system.lua — Gestione regioni
-- Responsabilita': inizializzare regioni, applicare danno, heal, detect collapse.
-- NON sa nulla di carte o UI.

local Utils = require("core.utils")

local RegionSystem = {}
RegionSystem.__index = RegionSystem

function RegionSystem.new(region_defs)
    local regions = {}
    for _, def in ipairs(region_defs) do
        regions[#regions + 1] = {
            id = def.id,
            name = def.name,
            pop = def.pop,
            stability = def.stability,
            economy = def.economy,
            health = def.health,
            emoji = def.emoji,
            color = def.color,
            collapsed = false,
            shields = 0,
            -- Valori originali per reference
            _base_stability = def.stability,
            _base_economy = def.economy,
            _base_health = def.health,
        }
    end
    return setmetatable({ regions = regions }, RegionSystem)
end

--- Trova regione per ID
function RegionSystem:get(id)
    for _, r in ipairs(self.regions) do
        if r.id == id then return r end
    end
    return nil
end

--- Restituisce tutte le regioni attive (non collassate)
function RegionSystem:active()
    return Utils.filter(self.regions, function(r) return not r.collapsed end)
end

--- Applica effetti a una regione specifica
-- effects: { stability = -10, economy = -5, health = -8 }
-- Restituisce il danno effettivo applicato (post-scudo)
function RegionSystem:apply_effects(region_id, effects, difficulty_mult)
    local r = self:get(region_id)
    if not r or r.collapsed then return {} end

    difficulty_mult = difficulty_mult or 1.0
    local applied = {}

    -- Calcola danno totale per scudo
    local total_dmg = 0
    for _, v in pairs(effects) do
        if v < 0 then total_dmg = total_dmg + math.abs(v) end
    end

    -- Scudo assorbe parte del danno
    local absorb = 0
    if r.shields > 0 and total_dmg > 0 then
        absorb = math.min(r.shields, math.floor(total_dmg * 0.3))
        r.shields = r.shields - absorb
    end

    -- Applica ogni effetto
    for stat, value in pairs(effects) do
        if r[stat] ~= nil then
            local adjusted = value * difficulty_mult
            -- Riduzione proporzionale dallo scudo
            if value < 0 and total_dmg > 0 and absorb > 0 then
                local pct = math.abs(value) / total_dmg
                adjusted = adjusted + (absorb * pct) -- riduce il danno
            end
            local old = r[stat]
            r[stat] = Utils.clamp(r[stat] + adjusted, 0, 100)
            applied[stat] = r[stat] - old
        end
    end

    -- Check collapse
    self:_check_collapse(r)

    return applied
end

--- Applica effetti a TUTTE le regioni attive
function RegionSystem:apply_effects_global(effects, difficulty_mult)
    local results = {}
    for _, r in ipairs(self:active()) do
        results[r.id] = self:apply_effects(r.id, effects, difficulty_mult)
    end
    return results
end

--- Heal di fine turno per tutte le regioni
function RegionSystem:heal_all(config)
    local healed = {}
    for _, r in ipairs(self:active()) do
        local base = config.heal_base
        local bonus = 0
        if r.stability > config.heal_bonus_threshold then
            bonus = bonus + config.heal_stability_bonus
        end
        if r.economy > config.heal_bonus_threshold then
            bonus = bonus + config.heal_economy_bonus
        end
        if r.health > config.heal_bonus_threshold then
            bonus = bonus + config.heal_health_bonus
        end

        local total = base + bonus
        local old_s, old_e, old_h = r.stability, r.economy, r.health

        r.stability = Utils.clamp(r.stability + total * config.heal_stability_mult, 0, 100)
        r.economy   = Utils.clamp(r.economy   + total * config.heal_economy_mult,   0, 100)
        r.health    = Utils.clamp(r.health     + total * config.heal_health_mult,    0, 100)

        -- Chance di generare scudo
        if r.stability > config.shield_spawn_stability_min then
            if math.random() < config.shield_spawn_chance then
                r.shields = r.shields + 1
            end
        end

        healed[r.id] = {
            stability = r.stability - old_s,
            economy = r.economy - old_e,
            health = r.health - old_h,
        }
    end
    return healed
end

--- Media pesata globale di una stat
function RegionSystem:global_stat(stat)
    local active = self:active()
    if #active == 0 then return 0 end
    local total_pop = Utils.sum(active, function(r) return r.pop end)
    local weighted = Utils.sum(active, function(r) return r[stat] * (r.pop / total_pop) end)
    return Utils.round(weighted)
end

--- Indice umanita' globale (media di tutte e 3 le stats)
function RegionSystem:humanity_index()
    local s = self:global_stat("stability")
    local e = self:global_stat("economy")
    local h = self:global_stat("health")
    return Utils.round((s + e + h) / 3)
end

--- Numero di regioni collassate
function RegionSystem:collapsed_count()
    local count = 0
    for _, r in ipairs(self.regions) do
        if r.collapsed then count = count + 1 end
    end
    return count
end

--- Tutte collassate?
function RegionSystem:all_collapsed()
    for _, r in ipairs(self.regions) do
        if not r.collapsed then return false end
    end
    return true
end

--- Internal: check if region should collapse
function RegionSystem:_check_collapse(r)
    if r.collapsed then return end
    local avg = (r.stability + r.economy + r.health) / 3
    if avg <= 5 then
        r.collapsed = true
    end
end

return RegionSystem
