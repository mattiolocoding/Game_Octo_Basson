-- ui/screens/game_screen.lua — Schermata di gioco principale
-- Orchestratore UI: coordina HUD, regioni, carte, ticker, animazioni.
-- NON contiene logica di gioco — solo input handling e rendering.

local Theme         = require("ui.theme")
local HUD           = require("ui.hud")
local CardRenderer  = require("ui.card_renderer")
local RegionRenderer= require("ui.region_renderer")
local NewsTicker    = require("ui.news_ticker")
local Animations    = require("ui.animations")
local Particles     = require("ui.particles")

local GameScreen = {}
GameScreen.__index = GameScreen

function GameScreen.new(game)
    return setmetatable({
        game = game,

        -- UI state (rendering only)
        hovered_card_uid = nil,
        hovered_region_id = nil,

        -- Sub-renderers
        ticker = NewsTicker.new(),
        anims = Animations.new(),
        particles = Particles.new(),

        -- Hitbox cache (aggiornato ogni frame)
        _card_hitboxes = {},
        _region_hitboxes = {},
        _play_btn_hitbox = nil,
        _end_turn_hitbox = nil,

        -- Layout positions (calcolati in resize)
        _ticker_y = 37,
        _humanity_y = 59,
        _regions_y = 105,
        _preview_y = 0,
        _hand_y = 0,
    }, GameScreen)
end

function GameScreen:enter()
    self.hovered_card_uid = nil
    self.hovered_region_id = nil
    self.ticker:set_text(self.game.news:ticker_text())
    self.anims = Animations.new()
    self.particles = Particles.new()
    self:_calc_layout()
end

function GameScreen:_calc_layout()
    local H = love.graphics.getHeight()
    self._ticker_y = 37
    self._humanity_y = 59
    self._regions_y = 105
    self._hand_y = H - Theme.card_height_sm - 20
    self._preview_y = self._regions_y + Theme.region_height + 12
end

function GameScreen:update(dt)
    self.ticker:update(dt)
    self.anims:update(dt)
    self.particles:update(dt)

    -- Aggiorna ticker text
    self.ticker:set_text(self.game.news:ticker_text())
end

function GameScreen:draw()
    local W = love.graphics.getWidth()
    local H = love.graphics.getHeight()
    local g = self.game

    -- Background
    love.graphics.setColor(Theme.bg)
    love.graphics.rectangle("fill", 0, 0, W, H)

    -- Apply screen shake
    love.graphics.push()
    self.anims:apply_shake()

    -- HUD top bar
    HUD.draw({
        turn = g.turns.current,
        max_turns = g.turns.max,
        chaos = g.chaos.current,
        max_chaos = g.chaos.max,
        score = g.score.score,
    })

    -- News ticker
    self.ticker:draw(self._ticker_y)

    -- Humanity index bar
    local hi = g.regions:humanity_index()
    local after_humanity = HUD.draw_humanity_bar({
        humanity_index = hi,
        active_regions = #g.regions:active(),
        global_stats = {
            stability = g.regions:global_stat("stability"),
            economy   = g.regions:global_stat("economy"),
            health    = g.regions:global_stat("health"),
        },
    }, self._humanity_y)

    -- Sinergie attive
    self:_draw_synergies(12, after_humanity + 2)

    -- Regioni
    local selected_card = g:get_selected_card()
    local need_region = selected_card and selected_card.targets == "region"
    self._region_hitboxes = RegionRenderer.draw_all(g.regions.regions, {
        y = self._regions_y,
        selected_id = g.selected_region_id,
        selectable = need_region,
        hovered_id = self.hovered_region_id,
    })

    -- Preview carta selezionata
    self._play_btn_hitbox = nil
    if selected_card then
        local can_play = g:can_play_selected()
        self._play_btn_hitbox = CardRenderer.draw_preview(
            selected_card,
            g.selected_region_id,
            can_play,
            12, self._preview_y, W - 24
        )
    end

    -- Synergy hints
    self:_draw_synergy_hints(12, self._preview_y + (selected_card and 110 or 0))

    -- Mano
    self:_draw_hand_area()

    -- Particles
    self.particles:draw()

    -- Floating numbers
    self.anims:draw_floats()

    love.graphics.pop()  -- end shake transform

    -- Flash overlay (fuori dal shake)
    self.anims:draw_flash()
end

function GameScreen:_draw_hand_area()
    local W = love.graphics.getWidth()
    local H = love.graphics.getHeight()
    local g = self.game

    -- Background mano
    local hand_area_y = self._hand_y - 10
    love.graphics.setColor(Theme.bg_dark)
    love.graphics.rectangle("fill", 0, hand_area_y, W, H - hand_area_y)
    love.graphics.setColor(Theme.border)
    love.graphics.rectangle("fill", 0, hand_area_y, W, 1)

    -- Label mano
    love.graphics.setFont(Theme.fonts.tiny)
    love.graphics.setColor(Theme.text_dark)
    love.graphics.print(string.format("MANO (%d)", #g.cards.hand), 12, hand_area_y + 4)

    -- Bottone fine turno
    local btn_w = 120
    local btn_h = 22
    local btn_x = W - btn_w - 12
    local btn_y = hand_area_y + 2
    local btn_hovered = self._end_turn_hovered

    love.graphics.setColor(Theme.blue[1], Theme.blue[2], Theme.blue[3], btn_hovered and 0.15 or 0)
    love.graphics.rectangle("fill", btn_x, btn_y, btn_w, btn_h, 4, 4)
    love.graphics.setColor(Theme.blue[1], Theme.blue[2], Theme.blue[3], btn_hovered and 1 or 0.4)
    love.graphics.rectangle("line", btn_x, btn_y, btn_w, btn_h, 4, 4)
    love.graphics.setFont(Theme.fonts.small)
    love.graphics.setColor(Theme.blue)
    love.graphics.printf("FINE TURNO >>", btn_x, btn_y + 4, btn_w, "center")
    self._end_turn_hitbox = { x = btn_x, y = btn_y, w = btn_w, h = btn_h }

    -- Carte
    self._card_hitboxes = CardRenderer.draw_hand(g.cards.hand, {
        selected_uid = g.selected_card_uid,
        hovered_uid = self.hovered_card_uid,
        chaos = g.chaos.current,
        y = self._hand_y,
    })
end

function GameScreen:_draw_synergies(x, y)
    local g = self.game
    if #g.synergies.triggered == 0 then return end

    love.graphics.setFont(Theme.fonts.tiny)
    for i, syn in ipairs(g.synergies.triggered) do
        local sx = x + (i - 1) * 160
        love.graphics.setColor(Theme.yellow[1], Theme.yellow[2], Theme.yellow[3], 0.8)
        love.graphics.print(
            string.format("!! %s x%.1f", syn.name, syn.multiplier),
            sx, y
        )
    end
end

function GameScreen:_draw_synergy_hints(x, y)
    local g = self.game
    local played_types = g.cards:played_types()
    -- Conta tipi giocati
    local count = 0
    for _ in pairs(played_types) do count = count + 1 end
    if count == 0 then return end

    local hints = g.synergies:possible_next(played_types)
    if #hints == 0 then return end

    love.graphics.setFont(Theme.fonts.tiny)
    for i, hint in ipairs(hints) do
        if i > 2 then break end
        local label = Theme.card_type_labels[hint.missing_type] or hint.missing_type
        love.graphics.setColor(Theme.text_dark)
        love.graphics.print(
            string.format(">> Gioca %s per %s (x%.1f)", label, hint.synergy.name, hint.synergy.multiplier),
            x, y + (i - 1) * 14
        )
    end
end

-- ═══════════════════════════════════════
-- INPUT
-- ═══════════════════════════════════════

function GameScreen:mousemoved(x, y)
    self.hovered_card_uid = nil
    self.hovered_region_id = nil
    self._end_turn_hovered = false

    -- Check cards
    for _, entry in ipairs(self._card_hitboxes) do
        local b = entry.bbox
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            self.hovered_card_uid = entry.card.uid
            break
        end
    end

    -- Check regions
    for _, entry in ipairs(self._region_hitboxes) do
        local b = entry.bbox
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            self.hovered_region_id = entry.region.id
            break
        end
    end

    -- Check end turn button
    if self._end_turn_hitbox then
        local b = self._end_turn_hitbox
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            self._end_turn_hovered = true
        end
    end
end

function GameScreen:mousepressed(x, y, button)
    if button ~= 1 then return end
    local g = self.game

    -- Check play button
    if self._play_btn_hitbox then
        local b = self._play_btn_hitbox
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            local result = g:play_selected_card()
            if result then
                self:_on_card_played(result)
            end
            return
        end
    end

    -- Check end turn button
    if self._end_turn_hitbox then
        local b = self._end_turn_hitbox
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            g:end_turn()
            return
        end
    end

    -- Check cards in hand
    for _, entry in ipairs(self._card_hitboxes) do
        local b = entry.bbox
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            g:select_card(entry.card.uid)
            return
        end
    end

    -- Check regions
    for _, entry in ipairs(self._region_hitboxes) do
        local b = entry.bbox
        if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
            if not entry.region.collapsed then
                g:select_region(entry.region.id)
            end
            return
        end
    end

    -- Click altrove = deseleziona
    g:deselect()
end

function GameScreen:keypressed(key)
    if key == "space" or key == "return" then
        local g = self.game
        if g:can_play_selected() then
            local result = g:play_selected_card()
            if result then self:_on_card_played(result) end
        end
    elseif key == "e" then
        self.game:end_turn()
    elseif key == "escape" then
        self.game:deselect()
    end
end

function GameScreen:resize(w, h)
    self:_calc_layout()
end

-- ═══════════════════════════════════════
-- FEEDBACK VISIVO
-- ═══════════════════════════════════════

function GameScreen:_on_card_played(result)
    -- Screen shake
    self.anims:shake(6, 0.25)
    self.anims:flash(Theme.red, 0.12)

    -- Particelle sulla regione colpita
    if result.target_region_id then
        for _, entry in ipairs(self._region_hitboxes) do
            if entry.region.id == result.target_region_id then
                local cx = entry.bbox.x + entry.bbox.w / 2
                local cy = entry.bbox.y + entry.bbox.h / 2
                self.particles:burst(cx, cy, "damage")
                break
            end
        end
    else
        -- Globale: particelle su tutte
        for _, entry in ipairs(self._region_hitboxes) do
            if not entry.region.collapsed then
                local cx = entry.bbox.x + entry.bbox.w / 2
                local cy = entry.bbox.y + entry.bbox.h / 2
                self.particles:burst(cx, cy, "damage", 6)
            end
        end
    end

    -- Sinergie
    if result.new_synergies and #result.new_synergies > 0 then
        self.anims:shake(10, 0.4)
        local W = love.graphics.getWidth()
        self.particles:burst(W / 2, 200, "combo", 20)
    end

    -- Collassi
    if result.new_collapses then
        for _, region_id in ipairs(result.new_collapses) do
            for _, entry in ipairs(self._region_hitboxes) do
                if entry.region.id == region_id then
                    local cx = entry.bbox.x + entry.bbox.w / 2
                    local cy = entry.bbox.y + entry.bbox.h / 2
                    self.particles:burst(cx, cy, "collapse")
                    self.anims:flash({1, 0.1, 0.1, 0.25}, 0.3)
                    break
                end
            end
        end
    end
end

--- Chiamato dal game quando il turno finisce (per effetti heal)
function GameScreen:on_turn_ended()
    -- Particelle heal leggere su regioni attive
    for _, entry in ipairs(self._region_hitboxes) do
        if not entry.region.collapsed then
            local cx = entry.bbox.x + entry.bbox.w / 2
            local cy = entry.bbox.y + entry.bbox.h / 2
            self.particles:burst(cx, cy, "heal", 4)
        end
    end
end

return GameScreen
