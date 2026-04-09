-- ui/card_renderer.lua — Disegna carte (mano, selezione, preview)
-- Solo rendering. Riceve dati carta + stato UI, disegna.

local Theme = require("ui.theme")
local Utils = require("core.utils")

local CardRenderer = {}

--- Disegna una singola carta
-- card: dati carta
-- x, y: posizione top-left
-- opts: { selected, hovered, disabled, small }
function CardRenderer.draw_card(card, x, y, opts)
    opts = opts or {}
    local w = opts.small and Theme.card_width_sm or Theme.card_width
    local h = opts.small and Theme.card_height_sm or Theme.card_height
    local type_color = Theme.card_types[card.type] or Theme.text_dim
    local rarity_color = Theme.rarity[card.rarity] or Theme.text_dim

    -- Offset per selezione
    local draw_y = y
    if opts.selected then
        draw_y = y - 8
    elseif opts.hovered and not opts.disabled then
        draw_y = y - 4
    end

    -- Background
    local bg = Theme.bg_card
    if opts.selected then
        bg = {type_color[1] * 0.15, type_color[2] * 0.15, type_color[3] * 0.15}
    elseif opts.hovered then
        bg = Theme.bg_hover
    end

    -- Disabilita alpha
    local alpha = opts.disabled and 0.35 or 1.0

    -- Card body
    love.graphics.setColor(bg[1], bg[2], bg[3], alpha)
    love.graphics.rectangle("fill", x, draw_y, w, h, Theme.radius, Theme.radius)

    -- Border
    local border = opts.selected and type_color or (opts.hovered and Theme.border_light or Theme.border)
    love.graphics.setColor(border[1], border[2], border[3], alpha)
    love.graphics.rectangle("line", x, draw_y, w, h, Theme.radius, Theme.radius)

    -- Glow se selezionata
    if opts.selected then
        love.graphics.setColor(type_color[1], type_color[2], type_color[3], 0.08)
        love.graphics.rectangle("fill", x - 2, draw_y - 2, w + 4, h + 4, Theme.radius + 2, Theme.radius + 2)
    end

    -- Costo (angolo in alto a destra)
    love.graphics.setFont(Theme.fonts.tiny)
    love.graphics.setColor(rarity_color[1], rarity_color[2], rarity_color[3], alpha)
    local cost_text = string.format("[%d]", card.cost)
    local cost_w = Theme.fonts.tiny:getWidth(cost_text)
    love.graphics.print(cost_text, x + w - cost_w - 4, draw_y + 3)

    -- Icona tipo (centro, grande)
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.setColor(type_color[1], type_color[2], type_color[3], alpha)
    local icon = Theme.card_type_icons[card.type] or "[?]"
    local icon_w = Theme.fonts.small:getWidth(icon)
    love.graphics.print(icon, x + (w - icon_w) / 2, draw_y + 14)

    -- Nome carta
    love.graphics.setFont(Theme.fonts.tiny)
    love.graphics.setColor(type_color[1], type_color[2], type_color[3], alpha)
    love.graphics.printf(card.name, x + 4, draw_y + 32, w - 8, "center")

    -- Descrizione
    love.graphics.setFont(Theme.fonts.tiny)
    love.graphics.setColor(Theme.text_dark[1], Theme.text_dark[2], Theme.text_dark[3], alpha)
    love.graphics.printf(card.desc, x + 4, draw_y + 58, w - 8, "center")

    -- Effetti (in basso)
    local eff_y = draw_y + h - 36
    local eff_items = {}
    for stat, value in pairs(card.effects) do
        eff_items[#eff_items + 1] = { stat = stat, value = value }
    end

    local eff_total_w = #eff_items * 38
    local eff_start_x = x + (w - eff_total_w) / 2

    love.graphics.setFont(Theme.fonts.tiny)
    for i, eff in ipairs(eff_items) do
        local ex = eff_start_x + (i - 1) * 38
        local label = Theme.stat_icons[eff.stat] or eff.stat
        local color = eff.value < 0 and Theme.red or Theme.green
        love.graphics.setColor(color[1], color[2], color[3], alpha * 0.8)
        love.graphics.print(string.format("%+d", eff.value), ex, eff_y)
        love.graphics.setColor(Theme.text_dark[1], Theme.text_dark[2], Theme.text_dark[3], alpha * 0.6)
        love.graphics.print(label, ex, eff_y + 10)
    end

    -- Target globale
    if card.targets == "all" then
        love.graphics.setFont(Theme.fonts.tiny)
        love.graphics.setColor(Theme.orange[1], Theme.orange[2], Theme.orange[3], alpha)
        love.graphics.printf("GLOBALE", x + 4, draw_y + h - 14, w - 8, "center")
    end

    -- Restituisce il bounding box (per hit testing)
    return { x = x, y = draw_y, w = w, h = h }
end

--- Disegna l'intera mano del giocatore
-- hand: lista carte
-- opts: { selected_uid, hovered_uid, chaos, y }
-- Restituisce lista di { card, bbox } per hit testing
function CardRenderer.draw_hand(hand, opts)
    opts = opts or {}
    local W = love.graphics.getWidth()
    local card_w = Theme.card_width_sm
    local gap = Theme.gap
    local total_w = #hand * (card_w + gap) - gap
    local start_x = (W - total_w) / 2
    local y = opts.y or (love.graphics.getHeight() - Theme.card_height_sm - 12)

    local hitboxes = {}

    for i, card in ipairs(hand) do
        local cx = start_x + (i - 1) * (card_w + gap)
        local is_selected = opts.selected_uid and card.uid == opts.selected_uid
        local is_hovered = opts.hovered_uid and card.uid == opts.hovered_uid
        local is_disabled = opts.chaos and card.cost > opts.chaos

        local bbox = CardRenderer.draw_card(card, cx, y, {
            selected = is_selected,
            hovered = is_hovered,
            disabled = is_disabled,
            small = true,
        })

        hitboxes[#hitboxes + 1] = { card = card, bbox = bbox }
    end

    return hitboxes
end

--- Disegna il pannello preview della carta selezionata
function CardRenderer.draw_preview(card, target_region, can_play, x, y, w)
    if not card then return end

    local type_color = Theme.card_types[card.type] or Theme.text_dim
    local h = 100

    -- Background
    love.graphics.setColor(0.04, 0.04, 0.16, 1)
    love.graphics.rectangle("fill", x, y, w, h, Theme.radius, Theme.radius)
    love.graphics.setColor(type_color[1], type_color[2], type_color[3], 0.3)
    love.graphics.rectangle("line", x, y, w, h, Theme.radius, Theme.radius)

    -- Icona + Nome
    love.graphics.setFont(Theme.fonts.normal)
    love.graphics.setColor(type_color)
    local icon = Theme.card_type_icons[card.type] or ""
    love.graphics.print(icon .. " " .. card.name, x + 10, y + 8)

    -- Descrizione
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.setColor(Theme.text_dim)
    love.graphics.print(card.desc, x + 10, y + 28)

    -- Istruzione selezione regione
    if card.targets == "region" and not target_region then
        love.graphics.setFont(Theme.fonts.small)
        love.graphics.setColor(Theme.orange)
        love.graphics.print(">> Seleziona una regione bersaglio", x + 10, y + 50)
    end

    -- Bottone SCATENA
    if can_play then
        local btn_w = w - 20
        local btn_h = 26
        local btn_x = x + 10
        local btn_y = y + h - btn_h - 8

        love.graphics.setColor(Theme.red[1], Theme.red[2], Theme.red[3], 0.9)
        love.graphics.rectangle("fill", btn_x, btn_y, btn_w, btn_h, 4, 4)
        love.graphics.setFont(Theme.fonts.small)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf(">> SCATENA <<", btn_x, btn_y + 6, btn_w, "center")

        return { x = btn_x, y = btn_y, w = btn_w, h = btn_h }  -- hitbox bottone
    end

    return nil
end

return CardRenderer
