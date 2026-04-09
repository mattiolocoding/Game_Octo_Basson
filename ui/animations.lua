-- ui/animations.lua — Screen shake, flash, floating numbers
-- Solo stato visivo. Zero logica di gioco.

local Utils = require("core.utils")
local Theme = require("ui.theme")

local Animations = {}
Animations.__index = Animations

function Animations.new()
    return setmetatable({
        -- Screen shake
        shake_x = 0,
        shake_y = 0,
        shake_intensity = 0,
        shake_duration = 0,
        shake_elapsed = 0,

        -- Flash overlay
        flash_color = {1, 1, 1, 0},
        flash_duration = 0,
        flash_elapsed = 0,

        -- Floating numbers
        floats = {},
        _float_id = 0,

        -- Pulse (per elementi che pulsano)
        pulse_t = 0,
    }, Animations)
end

--- Innesca screen shake
function Animations:shake(intensity, duration)
    self.shake_intensity = intensity or 6
    self.shake_duration = duration or 0.3
    self.shake_elapsed = 0
end

--- Innesca flash
function Animations:flash(color, duration)
    self.flash_color = color or {1, 1, 1, 0.3}
    self.flash_duration = duration or 0.15
    self.flash_elapsed = 0
end

--- Aggiunge un numero flottante (danno, heal, etc)
function Animations:add_float(x, y, text, color, duration)
    self._float_id = self._float_id + 1
    self.floats[#self.floats + 1] = {
        id = self._float_id,
        x = x,
        y = y,
        text = tostring(text),
        color = color or Theme.red,
        duration = duration or 0.8,
        elapsed = 0,
        start_y = y,
    }
end

function Animations:update(dt)
    -- Pulse globale
    self.pulse_t = self.pulse_t + dt
    if self.pulse_t > math.pi * 2 then
        self.pulse_t = self.pulse_t - math.pi * 2
    end

    -- Screen shake
    if self.shake_elapsed < self.shake_duration then
        self.shake_elapsed = self.shake_elapsed + dt
        local t = self.shake_elapsed / self.shake_duration
        local decay = 1 - t
        self.shake_x = (math.random() * 2 - 1) * self.shake_intensity * decay
        self.shake_y = (math.random() * 2 - 1) * self.shake_intensity * decay
    else
        self.shake_x = 0
        self.shake_y = 0
    end

    -- Flash
    if self.flash_elapsed < self.flash_duration then
        self.flash_elapsed = self.flash_elapsed + dt
    end

    -- Floating numbers
    local alive = {}
    for _, f in ipairs(self.floats) do
        f.elapsed = f.elapsed + dt
        if f.elapsed < f.duration then
            local t = f.elapsed / f.duration
            f.y = f.start_y - 40 * t  -- Sale di 40px
            alive[#alive + 1] = f
        end
    end
    self.floats = alive
end

--- Valore pulse (0..1) per animazioni cicliche
function Animations:pulse_value()
    return (math.sin(self.pulse_t * 3) + 1) / 2
end

--- Applica shake transform (chiamare prima di disegnare)
function Animations:apply_shake()
    love.graphics.translate(self.shake_x, self.shake_y)
end

--- Disegna flash overlay (chiamare dopo tutto il resto)
function Animations:draw_flash()
    if self.flash_elapsed < self.flash_duration then
        local t = self.flash_elapsed / self.flash_duration
        local alpha = self.flash_color[4] * (1 - t)
        love.graphics.setColor(self.flash_color[1], self.flash_color[2], self.flash_color[3], alpha)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    end
end

--- Disegna tutti i floating numbers
function Animations:draw_floats()
    for _, f in ipairs(self.floats) do
        local t = f.elapsed / f.duration
        local alpha = 1 - t
        love.graphics.setFont(Theme.fonts.medium)
        love.graphics.setColor(f.color[1], f.color[2], f.color[3], alpha)
        love.graphics.printf(f.text, f.x - 50, f.y, 100, "center")
    end
end

return Animations
