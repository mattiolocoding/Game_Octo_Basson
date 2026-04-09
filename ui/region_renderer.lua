-- ui/region_renderer.lua — Disegna regioni del mondo
-- Solo rendering. Riceve dati regione + stato UI, disegna.

local Theme = require("ui.theme")
local Utils = require("core.utils")

local RegionRenderer = {}

--- Disegna barra stat singola
local function draw_stat_bar(x, y, w, label, value, color)
    local h = 5

    -- Label + valore
    love.graphics.setFont(Theme.fonts.tiny)
    love.graphics.setColor(Theme.text_dark)
    love.graphics.print(label, x, y)

    local val_text = tostring(Utils.round(math.max(0, value)))
    local val_color = Theme.stat_color(value)
    love.graphics.setColor(val_color)
    local val_w = Theme.fonts.tiny:getWidth(val_text)
    love.graphics.print(val_text, x + w - val_w, y)

    -- Barra background
    local bar_y = y + 12
    love.graphics.setColor(Theme.border)
    love.graphics.rectangle("fill", x, bar_y, w, h, 2, 2)

    -- Barra fill
    local fill_w = w * Utils.clamp(value / 100, 0, 1)
    local fill_color = value < 25 and Theme.red or (value < 50 and Theme.orange or color)
    love.graphics.setColor(fill_color)
    love.graphics.rectangle("fill", x, bar_y, fill_w, h, 2, 2)

    return bar_y + h + 2
end

--- Disegna una singola regione
-- region: dati regione
-- x, y: posizione
-- opts: { selected, selectable, hovered }
-- Restituisce bounding box
function RegionRenderer.draw_region(region, x, y, opts)
    opts = opts or {}
    local w = Theme.region_width
    local h = Theme.region_height

    if region.collapsed then
        -- Regione collassata
        love.graphics.setColor(0.04, 0.04, 0.04, 0.6)
        love.graphics.rectangle("fill", x, y, w, h, Theme.radius, Theme.radius)
        love.graphics.setColor(0.15, 0.0, 0.0, 0.8)
        love.graphics.rectangle("line", x, y, w, h, Theme.radius, Theme.radius)

        love.graphics.setFont(Theme.fonts.medium)
        love.graphics.setColor(Theme.red[1], Theme.red[2], Theme.red[3], 0.5)
        love.graphics.printf("X", x, y + 10, w, "center")

        love.graphics.setFont(Theme.fonts.tiny)
        love.graphics.setColor(Theme.red[1], Theme.red[2], Theme.red[3], 0.6)
        love.graphics.printf(region.name, x + 4, y + 32, w - 8, "center")

        love.graphics.setFont(Theme.fonts.tiny)
        love.graphics.setColor(0.3, 0.05, 0.05, 0.8)
        love.graphics.printf("COLLASSATA", x + 4, y + 48, w - 8, "center")

        return { x = x, y = y, w = w, h = h }
    end

    -- Background
    local bg = Theme.bg_dark
    if opts.selected then
        bg = {region.color[1] * 0.1, region.color[2] * 0.1, region.color[3] * 0.1}
    elseif opts.hovered and opts.selectable then
        bg = Theme.bg_hover
    end
    love.graphics.setColor(bg)
    love.graphics.rectangle("fill", x, y, w, h, Theme.radius, Theme.radius)

    -- Border
    local border = opts.selected and region.color or (opts.hovered and Theme.border_light or Theme.border)
    love.graphics.setColor(border)
    love.graphics.rectangle("line", x, y, w, h, Theme.radius, Theme.radius)

    -- Selected glow
    if opts.selected then
        love.graphics.setColor(region.color[1], region.color[2], region.color[3], 0.06)
        love.graphics.rectangle("fill", x - 1, y - 1, w + 2, h + 2, Theme.radius + 1, Theme.radius + 1)
    end

    -- Nome regione
    love.graphics.setFont(Theme.fonts.tiny)
    love.graphics.setColor(Theme.text)
    love.graphics.print(region.emoji .. " " .. region.name, x + 6, y + 5)

    -- Popolazione
    love.graphics.setColor(Theme.text_dark)
    love.graphics.print(region.pop .. "M", x + 6, y + 18)

    -- Scudi
    if region.shields > 0 then
        love.graphics.setColor(Theme.blue)
        local shield_text = string.format("[S]x%d", region.shields)
        local sw = Theme.fonts.tiny:getWidth(shield_text)
        love.graphics.print(shield_text, x + w - sw - 6, y + 18)
    end

    -- Stat bars
    local stat_y = y + 34
    local stat_pad = 6
    local stat_w = w - stat_pad * 2

    stat_y = draw_stat_bar(x + stat_pad, stat_y, stat_w, "STB", region.stability, region.color)
    stat_y = draw_stat_bar(x + stat_pad, stat_y + 1, stat_w, "ECN", region.economy, region.color)
    stat_y = draw_stat_bar(x + stat_pad, stat_y + 1, stat_w, "HP",  region.health, region.color)

    return { x = x, y = y, w = w, h = h }
end

--- Disegna tutte le regioni in fila orizzontale
-- regions: lista regioni
-- opts: { selected_id, selectable, y, hovered_id }
-- Restituisce lista di { region, bbox }
function RegionRenderer.draw_all(regions, opts)
    opts = opts or {}
    local W = love.graphics.getWidth()
    local gap = Theme.gap
    local rw = Theme.region_width
    local total_w = #regions * (rw + gap) - gap
    local start_x = math.max(8, (W - total_w) / 2)
    local y = opts.y or 90

    local hitboxes = {}

    for i, region in ipairs(regions) do
        local rx = start_x + (i - 1) * (rw + gap)
        local is_selected = opts.selected_id and region.id == opts.selected_id
        local is_hovered = opts.hovered_id and region.id == opts.hovered_id

        local bbox = RegionRenderer.draw_region(region, rx, y, {
            selected = is_selected,
            selectable = opts.selectable and not region.collapsed,
            hovered = is_hovered,
        })

        hitboxes[#hitboxes + 1] = { region = region, bbox = bbox }
    end

    return hitboxes
end

return RegionRenderer
