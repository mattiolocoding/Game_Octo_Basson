-- data/cards.lua — Carte catastrofe
-- Solo dati. Ogni carta ha:
--   id, name, type, cost, targets ("all" o "region"), effects, desc, rarity
--
-- Per DLC: basta restituire una tabella con lo stesso formato.

return {
    -- ════════════════════════════════════════
    -- PANDEMIA (type = "disease")
    -- ════════════════════════════════════════
    {
        id = "flu", name = "Influenza Pandemica",
        type = "disease", cost = 2, targets = "all",
        effects = { health = -12, economy = -5 },
        desc = "Virus H5N1 muta. Pandemia globale.",
        rarity = "common",
    },
    {
        id = "superbug", name = "Superbatterio XDR",
        type = "disease", cost = 4, targets = "all",
        effects = { health = -22, economy = -10, stability = -8 },
        desc = "Resistenza totale agli antibiotici.",
        rarity = "rare",
    },
    {
        id = "hemorrhagic", name = "Febbre Emorragica",
        type = "disease", cost = 3, targets = "region",
        effects = { health = -30, stability = -15 },
        desc = "Ebola 2.0. Mortalita' al 40%.",
        rarity = "uncommon",
    },
    {
        id = "prion", name = "Malattia Prionica",
        type = "disease", cost = 5, targets = "all",
        effects = { health = -15, stability = -20 },
        desc = "Lenta, inesorabile, incurabile.",
        rarity = "epic",
    },
    {
        id = "bioweapon", name = "Arma Biologica",
        type = "disease", cost = 6, targets = "region",
        effects = { health = -40, stability = -25, economy = -15 },
        desc = "Laboratorio militare compromesso.",
        rarity = "legendary",
    },
    {
        id = "fungal", name = "Pandemia Fungina",
        type = "disease", cost = 3, targets = "all",
        effects = { health = -14, economy = -6 },
        desc = "Fungo resistente invade le citta'.",
        rarity = "uncommon",
    },

    -- ════════════════════════════════════════
    -- CONFLITTO (type = "war")
    -- ════════════════════════════════════════
    {
        id = "proxy", name = "Guerra Proxy",
        type = "war", cost = 2, targets = "region",
        effects = { stability = -20, economy = -10 },
        desc = "Superpotenze si scontrano per procura.",
        rarity = "common",
    },
    {
        id = "nuclear", name = "Escalation Nucleare",
        type = "war", cost = 7, targets = "all",
        effects = { stability = -30, health = -25, economy = -35 },
        desc = "L'impensabile accade.",
        rarity = "legendary",
    },
    {
        id = "civil", name = "Guerra Civile",
        type = "war", cost = 3, targets = "region",
        effects = { stability = -35, economy = -15, health = -10 },
        desc = "La nazione si divide.",
        rarity = "uncommon",
    },
    {
        id = "terror", name = "Ondata Terroristica",
        type = "war", cost = 2, targets = "region",
        effects = { stability = -25, economy = -8 },
        desc = "Attacchi coordinati multipli.",
        rarity = "common",
    },
    {
        id = "arms_race", name = "Corsa agli Armamenti",
        type = "war", cost = 3, targets = "all",
        effects = { stability = -12, economy = -12 },
        desc = "Ogni nazione si arma. La tensione sale.",
        rarity = "uncommon",
    },

    -- ════════════════════════════════════════
    -- ECONOMIA (type = "economic")
    -- ════════════════════════════════════════
    {
        id = "crash", name = "Crash di Borsa",
        type = "economic", cost = 3, targets = "all",
        effects = { economy = -20, stability = -8 },
        desc = "Black Monday 2.0.",
        rarity = "uncommon",
    },
    {
        id = "debt_crisis", name = "Crisi del Debito",
        type = "economic", cost = 4, targets = "region",
        effects = { economy = -35, stability = -15 },
        desc = "Default sovrano a catena.",
        rarity = "rare",
    },
    {
        id = "hyperinflation", name = "Iperinflazione",
        type = "economic", cost = 3, targets = "region",
        effects = { economy = -30, stability = -20 },
        desc = "La moneta perde ogni valore.",
        rarity = "uncommon",
    },
    {
        id = "supply_chain", name = "Rottura Supply Chain",
        type = "economic", cost = 2, targets = "all",
        effects = { economy = -12, health = -5 },
        desc = "I container non arrivano.",
        rarity = "common",
    },
    {
        id = "bank_run", name = "Corsa agli Sportelli",
        type = "economic", cost = 2, targets = "region",
        effects = { economy = -22, stability = -10 },
        desc = "Il panico svuota le banche.",
        rarity = "common",
    },

    -- ════════════════════════════════════════
    -- CYBER (type = "cyber")
    -- ════════════════════════════════════════
    {
        id = "grid_hack", name = "Attacco alla Rete Elettrica",
        type = "cyber", cost = 3, targets = "region",
        effects = { economy = -20, stability = -15, health = -8 },
        desc = "Grid elettrica compromessa.",
        rarity = "uncommon",
    },
    {
        id = "disinfo", name = "Disinformazione Totale",
        type = "cyber", cost = 2, targets = "all",
        effects = { stability = -15 },
        desc = "Nessuno sa piu' cosa e' vero.",
        rarity = "common",
    },
    {
        id = "ai_rogue", name = "AI Fuori Controllo",
        type = "cyber", cost = 5, targets = "all",
        effects = { economy = -18, stability = -18, health = -10 },
        desc = "L'intelligenza artificiale sfugge al controllo.",
        rarity = "epic",
    },
    {
        id = "ransomware", name = "Ransomware Globale",
        type = "cyber", cost = 3, targets = "all",
        effects = { economy = -16, stability = -6 },
        desc = "Ospedali, banche, governi: tutto bloccato.",
        rarity = "uncommon",
    },

    -- ════════════════════════════════════════
    -- CLIMA (type = "climate")
    -- ════════════════════════════════════════
    {
        id = "megaflood", name = "Mega-Alluvione",
        type = "climate", cost = 2, targets = "region",
        effects = { economy = -15, health = -10, stability = -8 },
        desc = "Citta' sommerse.",
        rarity = "common",
    },
    {
        id = "drought", name = "Siccita' Estrema",
        type = "climate", cost = 3, targets = "region",
        effects = { health = -20, economy = -12, stability = -10 },
        desc = "Carestia imminente.",
        rarity = "uncommon",
    },
    {
        id = "methane", name = "Rilascio Metano Artico",
        type = "climate", cost = 5, targets = "all",
        effects = { health = -10, economy = -10, stability = -10 },
        desc = "Punto di non ritorno climatico.",
        rarity = "epic",
    },
    {
        id = "supervolcano", name = "Super-Eruzione",
        type = "climate", cost = 6, targets = "all",
        effects = { health = -20, economy = -25, stability = -15 },
        desc = "Inverno vulcanico globale.",
        rarity = "legendary",
    },
    {
        id = "wildfire", name = "Mega-Incendio",
        type = "climate", cost = 2, targets = "region",
        effects = { health = -12, economy = -10 },
        desc = "Milioni di ettari in fiamme.",
        rarity = "common",
    },

    -- ════════════════════════════════════════
    -- SOCIALE (type = "social")
    -- ════════════════════════════════════════
    {
        id = "riot", name = "Rivolta Popolare",
        type = "social", cost = 2, targets = "region",
        effects = { stability = -30, economy = -10 },
        desc = "Le piazze bruciano.",
        rarity = "common",
    },
    {
        id = "migration", name = "Crisi Migratoria",
        type = "social", cost = 2, targets = "region",
        effects = { stability = -15, economy = -8 },
        desc = "Milioni in fuga.",
        rarity = "common",
    },
    {
        id = "extremism", name = "Movimento Estremista",
        type = "social", cost = 3, targets = "region",
        effects = { stability = -25, health = -10 },
        desc = "La ragione cede al fanatismo.",
        rarity = "uncommon",
    },
    {
        id = "brain_drain", name = "Fuga di Cervelli",
        type = "social", cost = 2, targets = "region",
        effects = { economy = -15, health = -8, stability = -5 },
        desc = "I migliori se ne vanno.",
        rarity = "common",
    },

    -- ════════════════════════════════════════
    -- GEOPOLITICA (type = "geopolitical")
    -- ════════════════════════════════════════
    {
        id = "hormuz", name = "Blocco Stretto di Hormuz",
        type = "geopolitical", cost = 3, targets = "all",
        effects = { economy = -18, stability = -8 },
        desc = "40% del petrolio mondiale bloccato.",
        rarity = "uncommon",
    },
    {
        id = "taiwan_strait", name = "Crisi dello Stretto",
        type = "geopolitical", cost = 5, targets = "all",
        effects = { economy = -22, stability = -20 },
        desc = "Taiwan sotto assedio. Chip shortage totale.",
        rarity = "rare",
    },
    {
        id = "trade_war", name = "Guerra Commerciale",
        type = "geopolitical", cost = 2, targets = "all",
        effects = { economy = -15 },
        desc = "Sanzioni incrociate paralizzano il commercio.",
        rarity = "common",
    },
    {
        id = "coup", name = "Colpo di Stato",
        type = "geopolitical", cost = 3, targets = "region",
        effects = { stability = -35, economy = -12 },
        desc = "Rovesciamento del governo.",
        rarity = "uncommon",
    },
    {
        id = "suez_block", name = "Blocco Canale di Suez",
        type = "geopolitical", cost = 2, targets = "all",
        effects = { economy = -14 },
        desc = "Il commercio globale si ferma.",
        rarity = "common",
    },
    {
        id = "arctic_claim", name = "Contesa Artica",
        type = "geopolitical", cost = 3, targets = "all",
        effects = { stability = -12, economy = -8 },
        desc = "Le potenze si contendono l'Artico.",
        rarity = "uncommon",
    },
}
