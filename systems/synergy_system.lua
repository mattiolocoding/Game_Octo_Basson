-- systems/synergy_system.lua — Rileva e applica sinergie tra tipi di carte
-- Quando il giocatore gioca tipi diversi nello stesso turno, rileva combo.

local Utils = require("core.utils")

local SynergySystem = {}
SynergySystem.__index = SynergySystem

function SynergySystem.new(synergy_defs)
    return setmetatable({
        _defs = synergy_defs,
        triggered = {},         -- Sinergie attivate questo turno
    }, SynergySystem)
end

--- Aggiunge sinergie (per DLC)
function SynergySystem:add_defs(synergies)
    for _, syn in ipairs(synergies) do
        self._defs[#self._defs + 1] = syn
    end
end

--- Controlla se ci sono nuove sinergie dato i tipi giocati
-- played_types: tabella { [type] = true, ... }
-- Restituisce lista di sinergie appena attivate (nuove questo check)
function SynergySystem:check(played_types)
    local newly_triggered = {}

    for _, syn in ipairs(self._defs) do
        -- Skip se già triggerata
        local already = false
        for _, t in ipairs(self.triggered) do
            if t.name == syn.name then already = true; break end
        end
        if already then goto continue end

        -- Controlla se tutti i tipi richiesti sono presenti
        local all_present = true
        for _, required_type in ipairs(syn.types) do
            if not played_types[required_type] then
                all_present = false
                break
            end
        end

        if all_present then
            self.triggered[#self.triggered + 1] = syn
            newly_triggered[#newly_triggered + 1] = syn
        end

        ::continue::
    end

    return newly_triggered
end

--- Sinergie possibili dato i tipi giocati (hint per UI)
-- Restituisce sinergie che richiedono 1 solo tipo mancante
function SynergySystem:possible_next(played_types)
    local hints = {}
    for _, syn in ipairs(self._defs) do
        -- Skip se già triggerata
        local already = false
        for _, t in ipairs(self.triggered) do
            if t.name == syn.name then already = true; break end
        end
        if already then goto continue end

        local missing = {}
        for _, required_type in ipairs(syn.types) do
            if not played_types[required_type] then
                missing[#missing + 1] = required_type
            end
        end

        if #missing == 1 then
            hints[#hints + 1] = {
                synergy = syn,
                missing_type = missing[1],
            }
        end

        ::continue::
    end
    return hints
end

--- Reset a fine turno
function SynergySystem:reset_turn()
    self.triggered = {}
end

return SynergySystem
