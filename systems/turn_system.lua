-- systems/turn_system.lua — Gestione fasi del turno
-- Sequenzia: play phase -> resolve -> humanity response -> next turn

local TurnSystem = {}
TurnSystem.__index = TurnSystem

function TurnSystem.new(max_turns)
    return setmetatable({
        current = 1,
        max = max_turns,
        phase = "play",   -- "play", "resolving", "humanity", "ended"
    }, TurnSystem)
end

function TurnSystem:is_game_over()
    return self.phase == "ended"
end

function TurnSystem:advance()
    self.current = self.current + 1
    self.phase = "play"
end

function TurnSystem:set_phase(phase)
    self.phase = phase
end

function TurnSystem:reset(max_turns)
    self.current = 1
    self.max = max_turns
    self.phase = "play"
end

return TurnSystem
