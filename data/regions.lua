-- data/regions.lua — Definizioni regioni del mondo
-- Solo dati. Nessuna logica.
-- Per aggiungere regioni via DLC, basta appendere a questa lista.

return {
    {
        id = "na",
        name = "Nord America",
        pop = 370,           -- milioni
        stability = 85,
        economy = 90,
        health = 88,
        emoji = "US",        -- usato come label, no emoji reali in LÖVE senza font speciali
        color = {0.29, 0.62, 1.0},  -- #4a9eff
    },
    {
        id = "eu",
        name = "Europa",
        pop = 450,
        stability = 82,
        economy = 85,
        health = 90,
        emoji = "EU",
        color = {1.0, 0.84, 0.0},   -- #ffd700
    },
    {
        id = "asia",
        name = "Asia",
        pop = 4600,
        stability = 70,
        economy = 75,
        health = 65,
        emoji = "AS",
        color = {1.0, 0.42, 0.42},  -- #ff6b6b
    },
    {
        id = "me",
        name = "Medio Oriente",
        pop = 410,
        stability = 45,
        economy = 60,
        health = 55,
        emoji = "ME",
        color = {1.0, 0.62, 0.26},  -- #ff9f43
    },
    {
        id = "africa",
        name = "Africa",
        pop = 1400,
        stability = 40,
        economy = 35,
        health = 40,
        emoji = "AF",
        color = {0.18, 0.84, 0.45}, -- #2ed573
    },
    {
        id = "sa",
        name = "Sud America",
        pop = 430,
        stability = 55,
        economy = 50,
        health = 60,
        emoji = "SA",
        color = {0.64, 0.61, 0.99}, -- #a29bfe
    },
    {
        id = "oceania",
        name = "Oceania",
        pop = 45,
        stability = 88,
        economy = 82,
        health = 92,
        emoji = "OC",
        color = {0.0, 0.81, 0.79},  -- #00cec9
    },
}
