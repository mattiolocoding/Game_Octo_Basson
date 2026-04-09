-- systems/news_system.lua — Generazione headlines per il ticker
-- Prende dati da data/events.lua. Nessuna logica di gioco.

local Utils = require("core.utils")
local events_data = require("data.events")

local NewsSystem = {}
NewsSystem.__index = NewsSystem

function NewsSystem.new()
    return setmetatable({
        messages = { "COLLAPSE -- Scegli le tue catastrofi." },
        max_messages = 8,
    }, NewsSystem)
end

--- Genera headline per una carta giocata
function NewsSystem:generate_card_headline(card_type, region_name)
    -- Prima prova headline specifica per tipo
    local type_headlines = events_data.type_headlines[card_type]
    local headline

    if type_headlines and math.random() > 0.4 then
        headline = Utils.random_element(type_headlines)
    else
        headline = Utils.random_element(events_data.headlines)
    end

    -- Sostituisci {region}
    headline = headline:gsub("{region}", region_name or "il mondo")
    return headline
end

--- Aggiungi un messaggio al ticker
function NewsSystem:push(message)
    table.insert(self.messages, 1, message)
    if #self.messages > self.max_messages then
        table.remove(self.messages)
    end
end

--- Genera e pusha headline per carta giocata
function NewsSystem:on_card_played(card_type, region_name)
    local headline = self:generate_card_headline(card_type, region_name)
    self:push(headline)
    return headline
end

--- Genera headline per risposta umanità
function NewsSystem:on_humanity_response(humanity_index)
    for _, resp in ipairs(events_data.humanity_responses) do
        if humanity_index >= resp.threshold then
            self:push(resp.icon .. " " .. resp.text)
            return resp
        end
    end
end

--- Genera headline per sinergia
function NewsSystem:on_synergy(synergy)
    self:push("!! COMBO: " .. synergy.name .. " -- " .. synergy.desc)
end

--- Headline per collasso regione
function NewsSystem:on_region_collapse(region_name)
    self:push("*** " .. region_name .. " E' COLLASSATA ***")
end

--- Testo completo per il ticker (join con separatore)
function NewsSystem:ticker_text()
    return table.concat(self.messages, "  ///  ")
end

function NewsSystem:reset()
    self.messages = { "COLLAPSE -- Scegli le tue catastrofi." }
end

return NewsSystem
