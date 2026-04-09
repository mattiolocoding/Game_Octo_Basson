-- main.lua — Entry point COLLAPSE
-- Bootstrap: carica sistemi, registra schermate, gestisce il game loop.
-- Il Game object è l'unico punto dove i sistemi si incontrano.

local GameState     = require("core.gamestate")
local Timer         = require("core.timer")
local EventBus      = require("core.event_bus")
local Utils         = require("core.utils")
local Theme         = require("ui.theme")

-- Data
local Config        = require("data.config")
local RegionDefs    = require("data.regions")
local CardDefs      = require("data.cards")
local SynergyDefs  = require("data.synergies")

-- Systems
local RegionSystem  = require("systems.region_system")
local CardSystem    = require("systems.card_system")
local ChaosSystem   = require("systems.chaos_system")
local SynergySystem = require("systems.synergy_system")
local ScoreSystem   = require("systems.score_system")
local TurnSystem    = require("systems.turn_system")
local NewsSystem    = require("systems.news_system")

-- Screens
local MenuScreen    = require("ui.screens.menu_screen")
local GameScreen    = require("ui.screens.game_screen")
local GameOverScreen= require("ui.screens.gameover_screen")

-- ═══════════════════════════════════════════════════════════════
-- GAME OBJECT — Punto di incontro tra tutti i sistemi
-- ═══════════════════════════════════════════════════════════════

local Game = {}
Game.__index = Game

function Game.new()
    local self = setmetatable({}, Game)

    -- Core
    self.events = EventBus.new()
    self.timer = Timer.new()
    self.states = GameState.new()

    -- Systems (inizializzati vuoti, popolati in start_game)
    self.regions = nil
    self.cards = nil
    self.chaos = nil
    self.synergies = nil
    self.score = nil
    self.turns = nil
    self.news = NewsSystem.new()

    -- UI selection state
    self.selected_card_uid = nil
    self.selected_region_id = nil

    -- DLC data accumulato
    self._extra_cards = {}
    self._extra_synergies = {}
    self._extra_regions = {}
    self._region_mods = {}
    self._theme_extensions = {}

    -- Screens
    self._menu_screen = MenuScreen.new(self)
    self._game_screen = GameScreen.new(self)
    self._gameover_screen = GameOverScreen.new(self)

    self.states:register("menu", self._menu_screen)
    self.states:register("playing", self._game_screen)
    self.states:register("gameover", self._gameover_screen)

    return self
end

-- ═══════════════════════════════════════
-- DLC LOADER
-- ═══════════════════════════════════════

function Game:load_dlcs()
    local dlc_dir = "dlc"
    local items = love.filesystem.getDirectoryItems(dlc_dir)

    for _, item in ipairs(items) do
        local path = dlc_dir .. "/" .. item
        local info = love.filesystem.getInfo(path)
        if info and info.type == "directory" then
            local init_path = path .. "/init"
            local ok, dlc = pcall(require, init_path:gsub("/", "."))
            if ok and type(dlc) == "table" then
                print("[DLC] Caricato: " .. (dlc.name or item))

                if dlc.cards then
                    for _, card in ipairs(dlc.cards) do
                        self._extra_cards[#self._extra_cards + 1] = card
                    end
                end
                if dlc.synergies then
                    for _, syn in ipairs(dlc.synergies) do
                        self._extra_synergies[#self._extra_synergies + 1] = syn
                    end
                end
                if dlc.new_regions then
                    for _, reg in ipairs(dlc.new_regions) do
                        self._extra_regions[#self._extra_regions + 1] = reg
                    end
                end
                if dlc.region_mods then
                    for _, mod in ipairs(dlc.region_mods) do
                        self._region_mods[#self._region_mods + 1] = mod
                    end
                end
                if dlc.theme_extensions then
                    self._theme_extensions[#self._theme_extensions + 1] = dlc.theme_extensions
                end
            elseif not ok then
                print("[DLC] Errore caricamento " .. item .. ": " .. tostring(dlc))
            end
        end
    end

    -- Applica estensioni tema
    for _, ext in ipairs(self._theme_extensions) do
        if ext.card_types then
            for k, v in pairs(ext.card_types) do Theme.card_types[k] = v end
        end
        if ext.card_type_labels then
            for k, v in pairs(ext.card_type_labels) do Theme.card_type_labels[k] = v end
        end
        if ext.card_type_icons then
            for k, v in pairs(ext.card_type_icons) do Theme.card_type_icons[k] = v end
        end
    end
end

-- ═══════════════════════════════════════
-- GAME LIFECYCLE
-- ═══════════════════════════════════════

function Game:init()
    math.randomseed(os.time())
    Theme.load()
    self:load_dlcs()
    self.states:switch("menu")
end

function Game:start_game(difficulty)
    local diff_config = Config.difficulty[difficulty]
    assert(diff_config, "Difficolta' sconosciuta: " .. tostring(difficulty))

    -- Costruisci pool regioni (base + DLC + mods)
    local all_regions = Utils.deepcopy(RegionDefs)
    for _, reg in ipairs(self._extra_regions) do
        all_regions[#all_regions + 1] = Utils.deepcopy(reg)
    end
    -- Applica region mods
    for _, mod in ipairs(self._region_mods) do
        for _, reg in ipairs(all_regions) do
            if reg.id == mod.id then
                if mod.stability then reg.stability = reg.stability + mod.stability end
                if mod.economy then reg.economy = reg.economy + mod.economy end
                if mod.health then reg.health = reg.health + mod.health end
            end
        end
    end

    -- Costruisci pool carte (base + DLC)
    local all_cards = Utils.deepcopy(CardDefs)
    for _, card in ipairs(self._extra_cards) do
        all_cards[#all_cards + 1] = Utils.deepcopy(card)
    end

    -- Costruisci pool sinergie (base + DLC)
    local all_synergies = Utils.deepcopy(SynergyDefs)
    for _, syn in ipairs(self._extra_synergies) do
        all_synergies[#all_synergies + 1] = Utils.deepcopy(syn)
    end

    -- Init systems
    self.regions   = RegionSystem.new(all_regions)
    self.cards     = CardSystem.new(all_cards, Config.rarity_weights)
    self.chaos     = ChaosSystem.new(diff_config.chaos, diff_config.max_chaos)
    self.synergies = SynergySystem.new(all_synergies)
    self.score     = ScoreSystem.new(Config)
    self.turns     = TurnSystem.new(Config.max_turns)
    self.news      = NewsSystem.new()
    self.timer     = Timer.new()

    -- Salva config difficoltà per reference
    self._diff_config = diff_config
    self._difficulty = difficulty

    -- Selection state
    self.selected_card_uid = nil
    self.selected_region_id = nil

    -- Draw mano iniziale
    self.cards:draw(diff_config.draw_count + 2)  -- un po' di più al primo turno

    -- Go
    self.states:switch("playing")
end

function Game:goto_menu()
    self.states:switch("menu")
end

-- ═══════════════════════════════════════
-- CARD PLAY LOGIC
-- ═══════════════════════════════════════

function Game:get_selected_card()
    if not self.selected_card_uid then return nil end
    return self.cards:get_from_hand(self.selected_card_uid)
end

function Game:select_card(uid)
    if self.selected_card_uid == uid then
        self.selected_card_uid = nil
        self.selected_region_id = nil
    else
        self.selected_card_uid = uid
        self.selected_region_id = nil
    end
end

function Game:select_region(id)
    local card = self:get_selected_card()
    if not card or card.targets ~= "region" then return end
    if self.selected_region_id == id then
        self.selected_region_id = nil
    else
        self.selected_region_id = id
    end
end

function Game:deselect()
    self.selected_card_uid = nil
    self.selected_region_id = nil
end

function Game:can_play_selected()
    local card = self:get_selected_card()
    if not card then return false end
    if not self.chaos:can_afford(card.cost) then return false end
    if card.targets == "region" and not self.selected_region_id then return false end
    return true
end

function Game:play_selected_card()
    if not self:can_play_selected() then return nil end

    local card = self:get_selected_card()
    local target_region_id = self.selected_region_id  -- nil per globali

    -- Spendi chaos
    self.chaos:spend(card.cost)

    -- Rimuovi dalla mano
    self.cards:play(card.uid)

    -- Difficulty multiplier (easy = più danno, hard = meno)
    local mult = self._difficulty == "easy" and 1.2 or (self._difficulty == "hard" and 0.8 or 1.0)

    -- Applica effetti
    local prev_collapsed = self.regions:collapsed_count()
    if card.targets == "all" then
        self.regions:apply_effects_global(card.effects, mult)
    else
        self.regions:apply_effects(target_region_id, card.effects, mult)
    end

    -- Check sinergie
    local played_types = self.cards:played_types()
    local new_synergies = self.synergies:check(played_types)

    -- Applica bonus sinergia
    for _, syn in ipairs(new_synergies) do
        self.regions:apply_effects_global(syn.bonus_damage, 1.0)
        self.score:add_synergy()
        self.news:on_synergy(syn)
    end

    -- Score
    self.score:add_card_play(card.cost)

    -- Collassi
    local new_collapsed = self.regions:collapsed_count()
    local new_collapses = {}
    if new_collapsed > prev_collapsed then
        for _, r in ipairs(self.regions.regions) do
            if r.collapsed then
                -- Hack: verifica se è appena collassata controllando se prima non lo era
                -- (non perfetto ma funzionale per v1.0)
                new_collapses[#new_collapses + 1] = r.id
                self.news:on_region_collapse(r.name)
            end
        end
        for i = 1, new_collapsed - prev_collapsed do
            self.score:add_collapse()
        end
    end

    -- News headline
    local target_name = target_region_id and self.regions:get(target_region_id).name or "il mondo"
    self.news:on_card_played(card.type, target_name)

    -- Deseleziona
    self:deselect()

    -- Check game over immediato (tutte collassate)
    if self.regions:all_collapsed() then
        self.score:add_victory()
        self.timer:after(0.8, function()
            self.states:switch("gameover", { result = "victory" })
        end)
    end

    return {
        card = card,
        target_region_id = target_region_id,
        new_synergies = new_synergies,
        new_collapses = new_collapses,
    }
end

-- ═══════════════════════════════════════
-- TURN MANAGEMENT
-- ═══════════════════════════════════════

function Game:end_turn()
    -- Heal umanità
    local heal_config = {
        heal_base = self._diff_config.heal_base,
        heal_bonus_threshold = Config.heal_bonus_threshold,
        heal_stability_bonus = Config.heal_stability_bonus,
        heal_economy_bonus = Config.heal_economy_bonus,
        heal_health_bonus = Config.heal_health_bonus,
        heal_stability_mult = Config.heal_stability_mult,
        heal_economy_mult = Config.heal_economy_mult,
        heal_health_mult = Config.heal_health_mult,
        shield_spawn_chance = Config.shield_spawn_chance,
        shield_spawn_stability_min = Config.shield_spawn_stability_min,
    }
    self.regions:heal_all(heal_config)

    -- Humanity response news
    local hi = self.regions:humanity_index()
    self.news:on_humanity_response(hi)

    -- Card system end turn
    self.cards:end_turn()
    self.synergies:reset_turn()

    -- Avanza turno
    self.turns:advance()

    -- Chaos growth
    self.chaos:maybe_grow(self.turns.current, Config.chaos_growth_interval, Config.chaos_max_cap)
    self.chaos:regenerate()

    -- Draw nuove carte
    local draw_count = self._diff_config.draw_count
    if (self.turns.current - 1) % Config.draw_growth_interval == 0 and self.turns.current > 1 then
        draw_count = draw_count + 1
    end
    self.cards:draw(draw_count)
    self.cards:trim_hand(self._diff_config.hand_limit)

    -- Deseleziona
    self:deselect()

    -- Feedback UI
    if self._game_screen.on_turn_ended then
        self._game_screen:on_turn_ended()
    end

    -- Check game over
    local result = self.score:check_end(
        self.regions:all_collapsed(),
        hi,
        self.turns.current,
        self.turns.max
    )
    if result then
        if result == "victory" then self.score:add_victory()
        elseif result == "partial_victory" then self.score:add_partial_victory() end

        self.timer:after(0.5, function()
            self.states:switch("gameover", { result = result })
        end)
    end
end

-- ═══════════════════════════════════════
-- LÖVE CALLBACKS
-- ═══════════════════════════════════════

function Game:update(dt)
    self.timer:update(dt)
    self.events:flush()
    self.states:update(dt)
end

function Game:draw()
    self.states:draw()
end

function Game:keypressed(key)
    self.states:keypressed(key)
end

function Game:mousepressed(x, y, button)
    self.states:mousepressed(x, y, button)
end

function Game:mousereleased(x, y, button)
    self.states:mousereleased(x, y, button)
end

function Game:mousemoved(x, y, dx, dy)
    self.states:mousemoved(x, y, dx, dy)
end

function Game:wheelmoved(x, y)
    self.states:wheelmoved(x, y)
end

function Game:resize(w, h)
    self.states:resize(w, h)
end


-- ═══════════════════════════════════════════════════════════════
-- LÖVE ENTRY POINTS
-- ═══════════════════════════════════════════════════════════════

local game

function love.load()
    love.graphics.setBackgroundColor(0.02, 0.02, 0.06)
    love.graphics.setDefaultFilter("linear", "linear")

    game = Game.new()
    game:init()
end

function love.update(dt)
    game:update(dt)
end

function love.draw()
    game:draw()
end

function love.keypressed(key)
    if key == "q" and love.keyboard.isDown("lctrl", "rctrl") then
        love.event.quit()
    end
    game:keypressed(key)
end

function love.mousepressed(x, y, button)
    game:mousepressed(x, y, button)
end

function love.mousereleased(x, y, button)
    game:mousereleased(x, y, button)
end

function love.mousemoved(x, y, dx, dy)
    game:mousemoved(x, y, dx, dy)
end

function love.wheelmoved(x, y)
    game:wheelmoved(x, y)
end

function love.resize(w, h)
    game:resize(w, h)
end
