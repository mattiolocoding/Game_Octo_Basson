-- data/config.lua — Costanti di bilanciamento
-- UNICA source of truth per tuning. Mai numeri magici nel codice.

return {
    -- Turni
    max_turns = 30,

    -- Difficoltà: chaos iniziale, heal rate, draw rate
    difficulty = {
        easy   = { chaos = 7, max_chaos = 7, heal_base = 3, draw_count = 4, hand_limit = 9 },
        normal = { chaos = 5, max_chaos = 5, heal_base = 5, draw_count = 3, hand_limit = 8 },
        hard   = { chaos = 4, max_chaos = 4, heal_base = 7, draw_count = 3, hand_limit = 7 },
    },

    -- Progressione chaos: ogni N turni, max_chaos += 1
    chaos_growth_interval = 4,
    chaos_max_cap = 12,

    -- Progressione draw: ogni N turni, draw_count += 1
    draw_growth_interval = 8,

    -- Collapse threshold: media stats sotto questo = regione collassata
    collapse_threshold = 5,

    -- Scudi: probabilità di spawn per turno se stability > soglia
    shield_spawn_chance = 0.25,
    shield_spawn_stability_min = 50,
    shield_absorb_pct = 0.30,

    -- Punteggio
    score_per_chaos_spent = 10,
    score_per_collapse = 100,
    score_per_synergy = 50,
    score_victory_bonus = 500,
    score_partial_victory = 300,

    -- Vittoria parziale: humanity index sotto questo a fine partita
    partial_victory_threshold = 40,

    -- Rarità: pesi per draw
    rarity_weights = {
        common    = 20,
        uncommon  = 12,
        rare      = 6,
        epic      = 3,
        legendary = 1,
    },

    -- Resilienza bonus per stats alte
    heal_bonus_threshold = 60,  -- se stat > 60, bonus heal
    heal_stability_bonus = 2,
    heal_economy_bonus = 1,
    heal_health_bonus = 1,

    -- Heal multipliers per tipo di stat
    heal_stability_mult = 0.6,
    heal_economy_mult = 0.8,
    heal_health_mult = 1.0,

    -- UI timing
    card_play_shake_duration = 0.3,
    ticker_speed = 80, -- pixel/sec
    float_number_duration = 0.8,
    float_number_rise = 40,
}
