-- ui/screens/gameover_screen.lua — Schermata fine partita
-- Mostra risultato, punteggio, stato regioni, bottone replay.

local Theme = require("ui.theme")
local Utils = require("core.utils")

local GameOverScreen = {}
GameOverScreen.__index = GameOverScreen

function GameOverScreen.new(game)
    return setmetatable({
        game = game,
        _result = nil,     -- "victory", "partial_victory", "defeat"
        _replay_btn = nil,
        _replay_hovered = false,
        _fade_in = 0,
    }, GameOverScreen)
end

function GameOverScreen:enter(data)
    self._result = data and data.result or "defeat"
    self._fade_in = 0
    self:_calc_layout()
end

function GameOverScreen:_calc_layout()
    local W = love.graphics.getWidth()
    local H = love.graphics.getHeight()
    local btn_w = 200
    local btn_h = 44
    self._replay_btn = {
        x = (W - btn_w) / 2,
        y = H - 80,
        w = btn_w,
        h = btn_h,
    }
end

function GameOverScreen:update(dt)
    self._fade_in = math.min(1, self._fade_in + dt * 2)
end

function GameOverScreen:draw()
    local W = love.graphics.getWidth()
    local H = love.graphics.getHeight()
    local g = self.game
    local alpha = self._fade_in

    -- Background
    love.graphics.setColor(Theme.bg[1], Theme.bg[2], Theme.bg[3], 1)
    love.graphics.rectangle("fill", 0, 0, W, H)

    local is_win = self._result == "victory" or self._result == "partial_victory"

    -- Risultato
    love.graphics.setFont(Theme.fonts.huge)
    local title, title_color
    if self._result == "victory" then
        title = "L'UMANITA' E' CADUTA"
        title_color = Theme.red
    elseif self._result == "partial_victory" then
        title = "VITTORIA PARZIALE"
        title_color = Theme.orange
    else
        title = "L'UMANITA' RESISTE"
        title_color = Theme.green
    end
    love.graphics.setColor(title_color[1], title_color[2], title_color[3], alpha)
    love.graphics.printf(title, 0, 60, W, "center")

    -- Stats
    love.graphics.setFont(Theme.fonts.normal)
    love.graphics.setColor(Theme.text_dim[1], Theme.text_dim[2], Theme.text_dim[3], alpha)
    love.graphics.printf(
        string.format(
            "Turno %d  |  Punteggio: %d  |  Regioni collassate: %d/7",
            g.turns.current, g.score.score, g.regions:collapsed_count()
        ),
        0, 110, W, "center"
    )

    -- Regioni
    local region_y = 160
    local reg_w = 120
    local gap = 10
    local total_w = #g.regions.regions * (reg_w + gap) - gap
    local start_x = (W - total_w) / 2

    love.graphics.setFont(Theme.fonts.small)
    for i, r in ipairs(g.regions.regions) do
        local rx = start_x + (i - 1) * (reg_w + gap)

        -- Background
        local bg_color = r.collapsed and {0.15, 0, 0} or {0, 0.1, 0}
        love.graphics.setColor(bg_color[1], bg_color[2], bg_color[3], alpha * 0.6)
        love.graphics.rectangle("fill", rx, region_y, reg_w, 50, 4, 4)

        -- Border
        local bdr = r.collapsed and Theme.red or Theme.green
        love.graphics.setColor(bdr[1], bdr[2], bdr[3], alpha * 0.5)
        love.graphics.rectangle("line", rx, region_y, reg_w, 50, 4, 4)

        -- Nome
        love.graphics.setColor(Theme.text[1], Theme.text[2], Theme.text[3], alpha)
        love.graphics.printf(r.name, rx + 4, region_y + 6, reg_w - 8, "center")

        -- Stato
        love.graphics.setFont(Theme.fonts.tiny)
        if r.collapsed then
            love.graphics.setColor(Theme.red[1], Theme.red[2], Theme.red[3], alpha)
            love.graphics.printf("COLLASSATA", rx + 4, region_y + 26, reg_w - 8, "center")
        else
            local avg = Utils.round((r.stability + r.economy + r.health) / 3)
            love.graphics.setColor(Theme.stat_color(avg))
            love.graphics.printf(string.format("%d%%", avg), rx + 4, region_y + 26, reg_w - 8, "center")
        end
        love.graphics.setFont(Theme.fonts.small)
    end

    -- Bottone replay
    local btn = self._replay_btn
    love.graphics.setColor(Theme.orange[1], Theme.orange[2], Theme.orange[3], self._replay_hovered and 0.15 or 0)
    love.graphics.rectangle("fill", btn.x, btn.y, btn.w, btn.h, Theme.radius, Theme.radius)
    love.graphics.setColor(Theme.orange[1], Theme.orange[2], Theme.orange[3], alpha)
    love.graphics.rectangle("line", btn.x, btn.y, btn.w, btn.h, Theme.radius, Theme.radius)
    love.graphics.setFont(Theme.fonts.medium)
    love.graphics.setColor(Theme.orange[1], Theme.orange[2], Theme.orange[3], alpha)
    love.graphics.printf("GIOCA ANCORA", btn.x, btn.y + 12, btn.w, "center")
end

function GameScreen:exit()
end

function GameOverScreen:mousemoved(x, y)
    self._replay_hovered = false
    if self._replay_btn then
        local b = self._replay_btn
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            self._replay_hovered = true
        end
    end
end

function GameOverScreen:mousepressed(x, y, button)
    if button ~= 1 then return end
    if self._replay_btn then
        local b = self._replay_btn
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            self.game:goto_menu()
        end
    end
end

function GameOverScreen:keypressed(key)
    if key == "return" or key == "space" then
        self.game:goto_menu()
    end
end

function GameOverScreen:resize(w, h)
    self:_calc_layout()
end

return GameOverScreen
