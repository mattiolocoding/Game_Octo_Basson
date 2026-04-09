-- core/event_bus.lua — Pub/Sub per comunicazione disaccoppiata
-- I sistemi non si parlano MAI direttamente. Tutto passa da qui.
--
-- Uso:
--   EventBus:on("card_played", function(data) ... end)
--   EventBus:emit("card_played", { card = card, region = region })

local EventBus = {}
EventBus.__index = EventBus

function EventBus.new()
    return setmetatable({
        _listeners = {},
        _queue = {},       -- Per eventi deferred (processati a fine frame)
        _once = {},        -- Listener one-shot
    }, EventBus)
end

--- Registra un listener permanente
function EventBus:on(event, fn, priority)
    if not self._listeners[event] then
        self._listeners[event] = {}
    end
    table.insert(self._listeners[event], {
        fn = fn,
        priority = priority or 0,
    })
    -- Ordina per priorità (alta prima)
    table.sort(self._listeners[event], function(a, b)
        return a.priority > b.priority
    end)
end

--- Registra un listener che si auto-rimuove dopo la prima chiamata
function EventBus:once(event, fn)
    if not self._once[event] then
        self._once[event] = {}
    end
    table.insert(self._once[event], fn)
end

--- Rimuovi tutti i listener di un evento
function EventBus:off(event)
    self._listeners[event] = nil
    self._once[event] = nil
end

--- Emetti un evento immediatamente (sincrono)
function EventBus:emit(event, data)
    -- Listener permanenti
    if self._listeners[event] then
        for _, listener in ipairs(self._listeners[event]) do
            listener.fn(data)
        end
    end
    -- Listener one-shot
    if self._once[event] then
        for _, fn in ipairs(self._once[event]) do
            fn(data)
        end
        self._once[event] = nil
    end
end

--- Accoda un evento per processamento deferred
function EventBus:defer(event, data)
    table.insert(self._queue, { event = event, data = data })
end

--- Processa tutti gli eventi in coda (chiamare a fine frame)
function EventBus:flush()
    local queue = self._queue
    self._queue = {}
    for _, item in ipairs(queue) do
        self:emit(item.event, item.data)
    end
end

--- Reset totale (utile per nuova partita)
function EventBus:clear()
    self._listeners = {}
    self._queue = {}
    self._once = {}
end

return EventBus
