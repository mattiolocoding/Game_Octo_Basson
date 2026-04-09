-- systems/card_system.lua — Gestione deck, mano, draw, discard
-- NON applica effetti. Solo gestione carte.

local Utils = require("core.utils")

local CardSystem = {}
CardSystem.__index = CardSystem

function CardSystem.new(card_defs, rarity_weights)
    return setmetatable({
        _card_pool = card_defs,        -- Pool da cui pescare (immutabile)
        _rarity_weights = rarity_weights,
        hand = {},                      -- Carte in mano
        played_this_turn = {},          -- Carte giocate nel turno corrente
        discard = {},                   -- Cimitero
    }, CardSystem)
end

--- Aggiunge carte al pool (per DLC)
function CardSystem:add_to_pool(cards)
    for _, card in ipairs(cards) do
        self._card_pool[#self._card_pool + 1] = card
    end
end

--- Pesca N carte dal pool con rarità pesata
function CardSystem:draw(count)
    local drawn = {}
    for i = 1, count do
        if #self.hand >= 10 then break end  -- Hard limit mano

        local card = Utils.weighted_random(self._card_pool, function(c)
            return self._rarity_weights[c.rarity] or 10
        end)

        -- Copia con UID unico
        local instance = Utils.deepcopy(card)
        instance.uid = Utils.uid()
        self.hand[#self.hand + 1] = instance
        drawn[#drawn + 1] = instance
    end
    return drawn
end

--- Gioca una carta dalla mano (la rimuove e la mette in played_this_turn)
-- Restituisce la carta o nil se non trovata
function CardSystem:play(uid)
    for i, card in ipairs(self.hand) do
        if card.uid == uid then
            table.remove(self.hand, i)
            self.played_this_turn[#self.played_this_turn + 1] = card
            return card
        end
    end
    return nil
end

--- Fine turno: sposta played_this_turn in discard, resetta
function CardSystem:end_turn()
    for _, card in ipairs(self.played_this_turn) do
        self.discard[#self.discard + 1] = card
    end
    self.played_this_turn = {}
end

--- Limita la mano a N carte (scarta le ultime)
function CardSystem:trim_hand(limit)
    while #self.hand > limit do
        local removed = table.remove(self.hand)
        self.discard[#self.discard + 1] = removed
    end
end

--- Tipi di carte giocate questo turno (per sinergie)
function CardSystem:played_types()
    local types = {}
    for _, card in ipairs(self.played_this_turn) do
        types[card.type] = true
    end
    return types
end

--- Trova carta in mano per UID
function CardSystem:get_from_hand(uid)
    for _, card in ipairs(self.hand) do
        if card.uid == uid then return card end
    end
    return nil
end

--- Reset completo (nuova partita)
function CardSystem:reset()
    self.hand = {}
    self.played_this_turn = {}
    self.discard = {}
end

return CardSystem
