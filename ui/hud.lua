-- ui/hud.lua — Top bar: chaos, punteggio, turno, indice umanità
-- Solo rendering. Riceve dati, disegna.

local Theme = require("ui.theme")
local Utils = require("core.utils")

local HUD = {}

--- Disegna la barra superiore
-- data: { turn, max_turns, chaos, max_chaos, score, humanity_index, global_stats }
function HUD.draw(data)
    local W = love.graphics.getWidth()
    local bar_h = 36

    -- Background barra
    love.graphics.setColor(Theme.bg_dark)
    love.graphics.rectangle("fill", 0, 0, W, bar_h)
    love.graphics.setColor(Theme.border)
    love.graphics.rectangle("fill", 0, bar_h, W, 1)

    -- Titolo
    love.graphics.setFont(Theme.fonts.medium)
    love.graphics.setColor(Theme.red)
    love.graphics.print("COLLAPSE", 12, 8)

    -- Turno
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.setColor(Theme.text_dim)
    love.graphics.print(
        string.format("Turno %d/%d", data.turn, data.max_turns),
        130, 11
    )

    -- Chaos (mana)
    local chaos_x = W - 280
    love.graphics.setColor(Theme.orange)
    love.graphics.print("[X]", chaos_x, 11)
    local chaos_color = data.chaos == 0 and Theme.red or Theme.orange
    love.graphics.setColor(chaos_color)
    love.graphics.print(
        string.format(" %d/%d Caos", data.chaos, data.max_chaos),
        chaos_x + 24, 11
    )

    -- Score
    local score_x = W - 140
    love.graphics.setColor(Theme.yellow)
    love.graphics.print(
        string.format("* %d", data.score),
        score_x, 11
    )
end

--- Disegna la barra dell'indice umanità (sotto il HUD)
function HUD.draw_humanity_bar(data, y)
    local W = love.graphics.getWidth()
    local bar_y = y or 37
    local section_h = 44

    love.graphics.setColor(0.03, 0.03, 0.10, 1)
    love.graphics.rectangle("fill", 0, bar_y, W, section_h)

    local pad = 12
    local hi = data.humanity_index

    -- Label + valore
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.setColor(Theme.text_dim)
    love.graphics.print("INDICE UMANITA'", pad, bar_y + 4)

    local hi_color = hi < 25 and Theme.red or (hi < 50 and Theme.orange or Theme.green)
    love.graphics.setFont(Theme.fonts.medium)
    love.graphics.setColor(hi_color)
    love.graphics.print(string.format("%d%%", hi), pad + 130, bar_y + 2)

    -- Regioni attive
    love.graphics.setFont(Theme.fonts.tiny)
    love.graphics.setColor(Theme.text_dark)
    love.graphics.print(
        string.format("(%d/7 regioni)", data.active_regions),
        pad + 180, bar_y + 6
    )

    -- Barra progresso
    local bar_x = pad
    local bar_w = W - pad * 2
    local bar_h = 8
    local bar_top = bar_y + 22

    love.graphics.setColor(Theme.border)
    love.graphics.rectangle("fill", bar_x, bar_top, bar_w, bar_h, 4, 4)

    local fill_w = bar_w * Utils.clamp(hi / 100, 0, 1)
    love.graphics.setColor(hi_color)
    love.graphics.rectangle("fill", bar_x, bar_top, fill_w, bar_h, 4, 4)

    -- Stats globali sotto la barra
    local stats_y = bar_top + bar_h + 4
    love.graphics.setFont(Theme.fonts.tiny)
    local stats = {
        { label = "STB", value = data.global_stats.stability },
        { label = "ECN", value = data.global_stats.economy },
        { label = "HP",  value = data.global_stats.health },
    }
    for i, s in ipairs(stats) do
        local sx = pad + (i - 1) * 80
        love.graphics.setColor(Theme.stat_color(s.value))
        love.graphics.print(
            string.format("[%s] %d", s.label, s.value),
            sx, stats_y
        )
    end

    return bar_y + section_h
end

return HUD
