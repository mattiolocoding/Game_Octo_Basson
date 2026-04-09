-- ui/news_ticker.lua — Barra scorrevole notizie breaking
-- Solo rendering + scroll offset.

local Theme = require("ui.theme")

local NewsTicker = {}
NewsTicker.__index = NewsTicker

function NewsTicker.new()
    return setmetatable({
        scroll_x = 0,
        text = "",
        speed = 80,  -- pixel/sec
        _text_width = 0,
    }, NewsTicker)
end

function NewsTicker:set_text(text)
    self.text = text
    -- Calcola larghezza approssimativa
    love.graphics.setFont(Theme.fonts.small)
    self._text_width = Theme.fonts.small:getWidth(text)
end

function NewsTicker:update(dt)
    self.scroll_x = self.scroll_x - self.speed * dt
    -- Reset quando il testo è completamente scorso
    if self.scroll_x < -self._text_width - 100 then
        self.scroll_x = love.graphics.getWidth()
    end
end

function NewsTicker:draw(y)
    local W = love.graphics.getWidth()
    local h = 22

    -- Background rosso
    love.graphics.setColor(0.75, 0.22, 0.17, 1)
    love.graphics.rectangle("fill", 0, y, W, h)

    -- Testo scrollante
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.setColor(1, 1, 1, 1)

    -- Clip al rettangolo
    love.graphics.setScissor(0, y, W, h)
    love.graphics.print(self.text, self.scroll_x, y + 4)
    love.graphics.setScissor()

    return y + h
end

return NewsTicker
