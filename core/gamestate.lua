-- core/gamestate.lua — State machine per schermate
-- Gestisce transizioni tra menu, gameplay, gameover.
-- Ogni stato è una tabella con :enter(), :exit(), :update(dt), :draw(), :keypressed(), etc.

local GameState = {}
GameState.__index = GameState

function GameState.new()
    return setmetatable({
        _current = nil,
        _current_name = nil,
        _states = {},
        _transitioning = false,
    }, GameState)
end

--- Registra uno stato
function GameState:register(name, state)
    self._states[name] = state
end

--- Cambia stato
-- data: tabella opzionale passata a :enter()
function GameState:switch(name, data)
    assert(self._states[name], "GameState: stato '" .. name .. "' non registrato")

    if self._current and self._current.exit then
        self._current:exit()
    end

    self._current_name = name
    self._current = self._states[name]

    if self._current.enter then
        self._current:enter(data)
    end
end

function GameState:current_name()
    return self._current_name
end

--- Forward dei callback LÖVE allo stato corrente
function GameState:update(dt)
    if self._current and self._current.update then
        self._current:update(dt)
    end
end

function GameState:draw()
    if self._current and self._current.draw then
        self._current:draw()
    end
end

function GameState:keypressed(key)
    if self._current and self._current.keypressed then
        self._current:keypressed(key)
    end
end

function GameState:mousepressed(x, y, button)
    if self._current and self._current.mousepressed then
        self._current:mousepressed(x, y, button)
    end
end

function GameState:mousereleased(x, y, button)
    if self._current and self._current.mousereleased then
        self._current:mousereleased(x, y, button)
    end
end

function GameState:mousemoved(x, y, dx, dy)
    if self._current and self._current.mousemoved then
        self._current:mousemoved(x, y, dx, dy)
    end
end

function GameState:wheelmoved(x, y)
    if self._current and self._current.wheelmoved then
        self._current:wheelmoved(x, y)
    end
end

function GameState:resize(w, h)
    if self._current and self._current.resize then
        self._current:resize(w, h)
    end
end

return GameState
