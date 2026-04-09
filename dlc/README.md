# Come creare un DLC per COLLAPSE

## Struttura

Crea una cartella in `dlc/` con un `init.lua`:

```
dlc/
  bioterror/
    init.lua
  space_threat/
    init.lua
```

## init.lua — Formato

Il file deve restituire una tabella con uno o più dei seguenti campi:

```lua
return {
    -- Nome visualizzato
    name = "Bioterror Expansion",

    -- Nuove carte (formato identico a data/cards.lua)
    cards = {
        {
            id = "anthrax",
            name = "Attacco all'Antrace",
            type = "disease",      -- Usa tipi esistenti o creane di nuovi
            cost = 4,
            targets = "region",    -- "region" o "all"
            effects = { health = -35, stability = -20 },
            desc = "Lettere mortali.",
            rarity = "rare",
        },
    },

    -- Nuove sinergie
    synergies = {
        {
            types = { "disease", "cyber" },
            name = "BIO-HACK",
            multiplier = 1.5,
            bonus_damage = { health = -8, stability = -5 },
            desc = "Virus biologico + virus informatico",
        },
    },

    -- Nuovi eventi/headlines (opzionale)
    events = {
        headlines = {
            "ALERT: Laboratorio BSL-4 compromesso in {region}",
        },
        type_headlines = {
            disease = {
                "Agente biologico rilasciato in {region}",
            },
        },
    },

    -- Modifiche regioni (opzionale, sovrascrive per ID)
    region_mods = {
        {
            id = "me",   -- ID regione esistente
            stability = -5,  -- Modificatore (sommato al base)
            economy = -3,
        },
    },

    -- Nuove regioni (opzionale)
    new_regions = {
        {
            id = "antarctic",
            name = "Antartide",
            pop = 5,
            stability = 95,
            economy = 10,
            health = 98,
            emoji = "AN",
            color = {0.8, 0.9, 1.0},
        },
    },
}
```

## Tipi di carte custom

Se vuoi aggiungere un nuovo tipo (es. "space"), devi anche fornire:
- Un entry in `Theme.card_types` (colore)
- Un entry in `Theme.card_type_labels` (label)
- Un entry in `Theme.card_type_icons` (icona testuale)

Per ora puoi farlo nel tuo `init.lua` con un campo `theme_extensions`:

```lua
theme_extensions = {
    card_types = { space = {0.5, 0.2, 0.8} },
    card_type_labels = { space = "Spazio" },
    card_type_icons = { space = "[SPC]" },
}
```

## Il sistema carica automaticamente

Al boot, `main.lua` scansiona `dlc/` e carica ogni `init.lua` trovato.
Le carte vengono aggiunte al pool, le sinergie al detector, etc.
Nessun codice da toccare nel core.
