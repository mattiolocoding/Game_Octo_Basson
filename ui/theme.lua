-- ui/theme.lua — Colori, font, spacing
-- UNICA source of truth per l'aspetto. Mai colori hardcoded altrove.

local Theme = {}

-- ═══════════════════════════════════════
-- PALETTE
-- ═══════════════════════════════════════
Theme.bg             = {0.02, 0.02, 0.06}      -- Background principale
Theme.bg_dark        = {0.04, 0.04, 0.10}      -- Panel background
Theme.bg_card        = {0.06, 0.06, 0.14}      -- Card background
Theme.bg_hover       = {0.08, 0.08, 0.18}      -- Card hover

Theme.border         = {0.10, 0.10, 0.18}      -- Bordi normali
Theme.border_light   = {0.15, 0.15, 0.25}      -- Bordi hover

Theme.text           = {0.93, 0.93, 0.93}      -- Testo principale
Theme.text_dim       = {0.53, 0.53, 0.53}      -- Testo secondario
Theme.text_dark      = {0.33, 0.33, 0.33}      -- Testo molto scuro

Theme.red            = {1.0, 0.28, 0.34}       -- #ff4757 - danno, collasso
Theme.orange         = {1.0, 0.65, 0.01}       -- #ffa502 - warning
Theme.yellow         = {1.0, 0.84, 0.0}        -- #ffd700 - legendary, score
Theme.green          = {0.18, 0.84, 0.45}      -- #2ed573 - heal, safe
Theme.blue           = {0.29, 0.62, 1.0}       -- #4a9eff - info, shields
Theme.purple         = {0.64, 0.61, 0.99}      -- #a29bfe - epic
Theme.cyan           = {0.0, 0.81, 0.79}       -- #00cec9 - oceania
Theme.pink           = {1.0, 0.42, 0.51}       -- #ff6b81 - social

-- Colori per tipo di carta
Theme.card_types = {
    disease      = {1.0, 0.28, 0.34},   -- Rosso
    war          = {1.0, 0.39, 0.28},   -- Arancio rosso
    economic     = {1.0, 0.65, 0.01},   -- Arancio
    cyber        = {0.49, 0.93, 0.62},  -- Verde chiaro
    climate      = {0.44, 0.63, 1.0},   -- Azzurro
    social       = {1.0, 0.42, 0.51},   -- Rosa
    geopolitical = {0.93, 0.80, 0.41},  -- Giallo scuro
}

-- Colori per rarità
Theme.rarity = {
    common    = {0.67, 0.67, 0.67},
    uncommon  = {0.18, 0.84, 0.45},
    rare      = {0.29, 0.62, 1.0},
    epic      = {0.64, 0.61, 0.99},
    legendary = {1.0, 0.84, 0.0},
}

-- Label per tipi di carta
Theme.card_type_labels = {
    disease      = "Pandemia",
    war          = "Conflitto",
    economic     = "Economia",
    cyber        = "Cyber",
    climate      = "Clima",
    social       = "Sociale",
    geopolitical = "Geopolitica",
}

-- Icone testuali (no emoji in LÖVE default font)
Theme.card_type_icons = {
    disease      = "[BIO]",
    war          = "[WAR]",
    economic     = "[ECO]",
    cyber        = "[CYB]",
    climate      = "[CLI]",
    social       = "[SOC]",
    geopolitical = "[GEO]",
}

Theme.stat_icons = {
    stability = "[STB]",
    economy   = "[ECN]",
    health    = "[HP]",
}

-- ═══════════════════════════════════════
-- SPACING
-- ═══════════════════════════════════════
Theme.padding     = 10
Theme.padding_sm  = 6
Theme.padding_lg  = 16
Theme.gap         = 8
Theme.gap_sm      = 4
Theme.gap_lg      = 12
Theme.radius      = 8
Theme.radius_sm   = 4

-- ═══════════════════════════════════════
-- CARDS
-- ═══════════════════════════════════════
Theme.card_width  = 120
Theme.card_height = 170
Theme.card_width_sm = 100
Theme.card_height_sm = 145

-- ═══════════════════════════════════════
-- REGIONS
-- ═══════════════════════════════════════
Theme.region_width = 130
Theme.region_height = 120

-- ═══════════════════════════════════════
-- FONTS (inizializzati in Theme.load())
-- ═══════════════════════════════════════
Theme.fonts = {}

function Theme.load()
    -- Usiamo il font di default di LÖVE con diverse dimensioni
    -- In produzione si può sostituire con un .ttf custom
    Theme.fonts.tiny   = love.graphics.newFont(9)
    Theme.fonts.small  = love.graphics.newFont(11)
    Theme.fonts.normal = love.graphics.newFont(13)
    Theme.fonts.medium = love.graphics.newFont(16)
    Theme.fonts.large  = love.graphics.newFont(22)
    Theme.fonts.huge   = love.graphics.newFont(36)
    Theme.fonts.title  = love.graphics.newFont(52)
end

-- ═══════════════════════════════════════
-- HELPERS
-- ═══════════════════════════════════════

--- Colore con alpha modificata
function Theme.with_alpha(color, alpha)
    return { color[1], color[2], color[3], alpha }
end

--- Colore lerp
function Theme.lerp_color(a, b, t)
    return {
        a[1] + (b[1] - a[1]) * t,
        a[2] + (b[2] - a[2]) * t,
        a[3] + (b[3] - a[3]) * t,
        (a[4] or 1) + ((b[4] or 1) - (a[4] or 1)) * t,
    }
end

--- Colore stat basato sul valore (rosso < 25, arancio < 50, normale > 50)
function Theme.stat_color(value)
    if value < 25 then return Theme.red
    elseif value < 50 then return Theme.orange
    else return Theme.text_dim end
end

return Theme
