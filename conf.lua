-- conf.lua — LÖVE configuration
-- Qui si settano window, moduli, identità. Niente logica.

function love.conf(t)
    t.identity = "collapse"
    t.version = "11.4"

    t.window.title = "COLLAPSE"
    t.window.width = 1280
    t.window.height = 720
    t.window.resizable = true
    t.window.minwidth = 960
    t.window.minheight = 540
    t.window.vsync = 1

    -- Moduli attivi
    t.modules.audio = true
    t.modules.graphics = true
    t.modules.image = true
    t.modules.keyboard = true
    t.modules.math = true
    t.modules.mouse = true
    t.modules.sound = true
    t.modules.system = true
    t.modules.timer = true
    t.modules.window = true
    t.modules.font = true

    -- Moduli non necessari
    t.modules.joystick = false
    t.modules.physics = false
    t.modules.touch = false
    t.modules.video = false
    t.modules.thread = false
end
