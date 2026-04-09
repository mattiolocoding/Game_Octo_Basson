-- ui/particles.lua — Effetti particellari
-- Particelle leggere custom. Niente love.graphics.newParticleSystem, più controllo.

local Theme = require("ui.theme")

local Particles = {}
Particles.__index = Particles

function Particles.new()
    return setmetatable({
        _particles = {},
    }, Particles)
end

--- Burst di particelle da un punto
-- style: "damage", "collapse", "combo", "heal"
function Particles:burst(x, y, style, count)
    count = count or 12
    local color, speed, life, size

    if style == "damage" then
        color = Theme.red
        speed = 80
        life = 0.6
        size = 3
    elseif style == "collapse" then
        color = Theme.red
        speed = 150
        life = 1.2
        size = 4
        count = 30
    elseif style == "combo" then
        color = Theme.yellow
        speed = 120
        life = 0.8
        size = 3
    elseif style == "heal" then
        color = Theme.green
        speed = 40
        life = 0.5
        size = 2
        count = 6
    else
        color = Theme.text_dim
        speed = 60
        life = 0.5
        size = 2
    end

    for i = 1, count do
        local angle = math.random() * math.pi * 2
        local spd = speed * (0.5 + math.random() * 0.5)
        self._particles[#self._particles + 1] = {
            x = x,
            y = y,
            vx = math.cos(angle) * spd,
            vy = math.sin(angle) * spd,
            life = life * (0.7 + math.random() * 0.3),
            max_life = life,
            size = size * (0.5 + math.random() * 0.5),
            color = {
                color[1] + (math.random() - 0.5) * 0.1,
                color[2] + (math.random() - 0.5) * 0.1,
                color[3] + (math.random() - 0.5) * 0.1,
            },
        }
    end
end

function Particles:update(dt)
    local alive = {}
    for _, p in ipairs(self._particles) do
        p.life = p.life - dt
        if p.life > 0 then
            p.x = p.x + p.vx * dt
            p.y = p.y + p.vy * dt
            -- Friction
            p.vx = p.vx * 0.97
            p.vy = p.vy * 0.97
            alive[#alive + 1] = p
        end
    end
    self._particles = alive
end

function Particles:draw()
    for _, p in ipairs(self._particles) do
        local t = p.life / p.max_life
        local alpha = t
        love.graphics.setColor(p.color[1], p.color[2], p.color[3], alpha)
        love.graphics.rectangle("fill",
            p.x - p.size * t / 2,
            p.y - p.size * t / 2,
            p.size * t,
            p.size * t
        )
    end
end

function Particles:clear()
    self._particles = {}
end

return Particles
