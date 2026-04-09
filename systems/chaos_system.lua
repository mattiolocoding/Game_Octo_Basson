-- systems/chaos_system.lua — Risorsa Caos (mana del giocatore)
-- Gestisce spesa, rigenerazione, e crescita progressiva.

local ChaosSystem = {}
ChaosSystem.__index = ChaosSystem

function ChaosSystem.new(initial, max)
    return setmetatable({
        current = initial,
        max = max,
        _base_max = max,
    }, ChaosSystem)
end

--- Può permettersi il costo?
function ChaosSystem:can_afford(cost)
    return self.current >= cost
end

--- Spendi chaos. Restituisce true se riesce.
function ChaosSystem:spend(cost)
    if not self:can_afford(cost) then return false end
    self.current = self.current - cost
    return true
end

--- Rigenera a fine turno (riempie al max)
function ChaosSystem:regenerate()
    self.current = self.max
end

--- Crescita progressiva del max chaos
-- Chiamare ogni turno, incrementa se il turno è multiplo dell'intervallo
function ChaosSystem:maybe_grow(turn, interval, cap)
    if turn > 1 and (turn - 1) % interval == 0 then
        self.max = math.min(cap, self.max + 1)
    end
end

--- Reset
function ChaosSystem:reset(initial, max)
    self.current = initial
    self.max = max
    self._base_max = max
end

return ChaosSystem
