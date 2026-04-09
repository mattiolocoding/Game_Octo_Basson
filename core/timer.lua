-- core/timer.lua — Tween/delay engine
-- Gestisce animazioni, delay, e callback temporizzate.
-- Nessuna dipendenza esterna. Update-driven.

local Timer = {}
Timer.__index = Timer

function Timer.new()
    return setmetatable({
        _tweens = {},
        _delays = {},
        _id = 0,
    }, Timer)
end

function Timer:_next_id()
    self._id = self._id + 1
    return self._id
end

--- Tween: interpola un valore nel tempo
-- target: tabella con i campi da interpolare
-- props: { campo = valore_finale, ... }
-- duration: secondi
-- opts: { ease = "linear"|"quad"|"cubic"|"back", on_complete = fn }
function Timer:tween(target, props, duration, opts)
    opts = opts or {}
    local id = self:_next_id()
    local start_vals = {}
    for k, _ in pairs(props) do
        start_vals[k] = target[k]
    end
    self._tweens[id] = {
        target = target,
        props = props,
        start_vals = start_vals,
        duration = duration,
        elapsed = 0,
        ease = opts.ease or "quad",
        on_complete = opts.on_complete,
    }
    return id
end

--- Delay: esegui callback dopo N secondi
function Timer:after(delay, fn)
    local id = self:_next_id()
    self._delays[id] = {
        remaining = delay,
        fn = fn,
    }
    return id
end

--- Every: esegui callback ogni N secondi, count volte (nil = infinito)
function Timer:every(interval, fn, count)
    local id = self:_next_id()
    self._delays[id] = {
        remaining = interval,
        interval = interval,
        fn = fn,
        count = count, -- nil = infinito
        current = 0,
    }
    return id
end

--- Cancella un tween o delay
function Timer:cancel(id)
    self._tweens[id] = nil
    self._delays[id] = nil
end

--- Cancella tutto
function Timer:clear()
    self._tweens = {}
    self._delays = {}
end

-- Easing functions
local function ease_linear(t) return t end
local function ease_quad(t) return t * t end
local function ease_quad_out(t) return 1 - (1 - t) * (1 - t) end
local function ease_cubic(t) return t * t * t end
local function ease_back(t)
    local s = 1.70158
    return t * t * ((s + 1) * t - s)
end
local function ease_elastic(t)
    if t == 0 or t == 1 then return t end
    return -math.pow(2, 10 * (t - 1)) * math.sin((t - 1.1) * 5 * math.pi)
end

local EASING = {
    linear = ease_linear,
    quad = ease_quad,
    quad_out = ease_quad_out,
    cubic = ease_cubic,
    back = ease_back,
    elastic = ease_elastic,
}

function Timer:update(dt)
    -- Update tweens
    local finished_tweens = {}
    for id, tw in pairs(self._tweens) do
        tw.elapsed = tw.elapsed + dt
        local t = math.min(tw.elapsed / tw.duration, 1)
        local eased = (EASING[tw.ease] or ease_quad)(t)

        for k, target_val in pairs(tw.props) do
            tw.target[k] = tw.start_vals[k] + (target_val - tw.start_vals[k]) * eased
        end

        if t >= 1 then
            -- Assicura valori finali esatti
            for k, target_val in pairs(tw.props) do
                tw.target[k] = target_val
            end
            finished_tweens[#finished_tweens + 1] = { id = id, on_complete = tw.on_complete }
        end
    end
    for _, ft in ipairs(finished_tweens) do
        self._tweens[ft.id] = nil
        if ft.on_complete then ft.on_complete() end
    end

    -- Update delays
    local finished_delays = {}
    for id, d in pairs(self._delays) do
        d.remaining = d.remaining - dt
        if d.remaining <= 0 then
            d.fn()
            if d.interval then
                d.current = (d.current or 0) + 1
                if d.count and d.current >= d.count then
                    finished_delays[#finished_delays + 1] = id
                else
                    d.remaining = d.remaining + d.interval
                end
            else
                finished_delays[#finished_delays + 1] = id
            end
        end
    end
    for _, id in ipairs(finished_delays) do
        self._delays[id] = nil
    end
end

return Timer
