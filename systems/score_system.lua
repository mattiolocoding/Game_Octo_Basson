-- systems/score_system.lua — Punteggio e condizioni vittoria/sconfitta

local ScoreSystem = {}
ScoreSystem.__index = ScoreSystem

function ScoreSystem.new(config)
    return setmetatable({
        score = 0,
        _config = config,
    }, ScoreSystem)
end

function ScoreSystem:add_card_play(cost)
    self.score = self.score + cost * self._config.score_per_chaos_spent
end

function ScoreSystem:add_collapse()
    self.score = self.score + self._config.score_per_collapse
end

function ScoreSystem:add_synergy()
    self.score = self.score + self._config.score_per_synergy
end

function ScoreSystem:add_victory()
    self.score = self.score + self._config.score_victory_bonus
end

function ScoreSystem:add_partial_victory()
    self.score = self.score + self._config.score_partial_victory
end

--- Determina lo stato di fine partita
-- Restituisce: nil (partita in corso), "victory", "partial_victory", "defeat"
function ScoreSystem:check_end(all_collapsed, humanity_index, turn, max_turns)
    if all_collapsed then
        return "victory"
    end
    if turn > max_turns then
        if humanity_index <= self._config.partial_victory_threshold then
            return "partial_victory"
        else
            return "defeat"
        end
    end
    return nil
end

function ScoreSystem:reset()
    self.score = 0
end

return ScoreSystem
