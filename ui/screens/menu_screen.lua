-- ui/screens/menu_screen.lua — Schermata menu principale
-- Selezione difficoltà e avvio partita.

local Theme = require("ui.theme")

local MenuScreen = {}
MenuScreen.__index = MenuScreen

function MenuScreen.new(game)
    return setmetatable({
        game = game,
        hovered_btn = nil,
        _buttons = {},
        _title_pulse = 0,
    }, MenuScreen)
end

function MenuScreen:enter()
    self.hovered_btn = nil
    self._title_pulse = 0

    local W = love.graphics.getWidth()
    local H = love.graphics.getHeight()
    local btn_w = 200
    local btn_h = 60
    local gap = 16
    local total_w = 3 * btn_w + 2 * gap
    local start_x = (W - total_w) / 2
    local btn_y = H / 2 + 30

    self._buttons = {
        { id = "easy",   label = "FACILE",    desc = "7 Caos / Umanita' debole",     color = Theme.green,  x = start_x, y = btn_y, w = btn_w, h = btn_h },
        { id = "normal", label = "NORMALE",   desc = "5 Caos / Equilibrato",          color = Theme.orange, x = start_x + btn_w + gap, y = btn_y, w = btn_w, h = btn_h },
        { id = "hard",   label = "DIFFICILE", desc = "4 Caos / Umanita' resiliente", color = Theme.red,    x = start_x + (btn_w + gap) * 2, y = btn_y, w = btn_w, h = btn_h },
    }
end

function MenuScreen:update(dt)
    self._title_pulse = self._title_pulse + dt
end

function MenuScreen:draw()
    local W = love.graphics.getWidth()
    local H = love.graphics.getHeight()

    -- Background
    love.graphics.setColor(Theme.bg)
    love.graphics.rectangle("fill", 0, 0, W, H)

    -- Titolo con pulse
    local pulse = math.sin(self._title_pulse * 2) * 0.1 + 0.9
    love.graphics.setFont(Theme.fonts.title)
    love.graphics.setColor(Theme.red[1] * pulse, Theme.red[2] * pulse, Theme.red[3] * pulse)
    love.graphics.printf("COLLAPSE", 0, H / 2 - 120, W, "center")

    -- Sottotitolo
    love.graphics.setFont(Theme.fonts.normal)
    love.graphics.setColor(Theme.text_dim)
    love.graphics.printf("Sei la catastrofe. Testa la resilienza umana.", 0, H / 2 - 55, W, "center")

    -- Bottoni difficoltà
    for _, btn in ipairs(self._buttons) do
        local hovered = self.hovered_btn == btn.id
        local bg_alpha = hovered and 0.12 or 0
        local border_alpha = hovered and 1 or 0.3

        -- Background hover
        love.graphics.setColor(btn.color[1], btn.color[2], btn.color[3], bg_alpha)
        love.graphics.rectangle("fill", btn.x, btn.y, btn.w, btn.h, Theme.radius, Theme.radius)

        -- Border
        love.graphics.setColor(btn.color[1], btn.color[2], btn.color[3], border_alpha)
        love.graphics.rectangle("line", btn.x, btn.y, btn.w, btn.h, Theme.radius, Theme.radius)

        -- Label
        love.graphics.setFont(Theme.fonts.medium)
        love.graphics.setColor(btn.color)
        love.graphics.printf(btn.label, btn.x, btn.y + 12, btn.w, "center")

        -- Descrizione
        love.graphics.setFont(Theme.fonts.tiny)
        love.graphics.setColor(Theme.text_dark)
        love.graphics.printf(btn.desc, btn.x, btn.y + 35, btn.w, "center")
    end

    -- Istruzioni in basso
    love.graphics.setFont(Theme.fonts.tiny)
    love.graphics.setColor(Theme.text_dark)
    love.graphics.printf(
        "Gioca carte catastrofe. Combina tipi per sinergie. 30 turni per distruggere il mondo.",
        W / 2 - 250, H - 50, 500, "center"
    )
end

function MenuScreen:mousemoved(x, y)
    self.hovered_btn = nil
    for _, btn in ipairs(self._buttons) do
        if x >= btn.x and x <= btn.x + btn.w and y >= btn.y and y <= btn.y + btn.h then
            self.hovered_btn = btn.id
            break
        end
    end
end

function MenuScreen:mousepressed(x, y, button)
    if button ~= 1 then return end
    for _, btn in ipairs(self._buttons) do
        if x >= btn.x and x <= btn.x + btn.w and y >= btn.y and y <= btn.y + btn.h then
            self.game:start_game(btn.id)
            break
        end
    end
end

function MenuScreen:resize(w, h)
    self:enter()  -- Ricalcola posizioni
end

return MenuScreen
