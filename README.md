# COLLAPSE — You are the catastrophe.

## Architettura

```
collapse/
├── main.lua              # Entry point, bootstrap
├── conf.lua              # LÖVE config (window, modules)
│
├── core/                 # Engine core — NON toccare per DLC
│   ├── gamestate.lua     # State machine (menu, playing, gameover)
│   ├── event_bus.lua     # Pub/sub per comunicazione tra sistemi
│   ├── timer.lua         # Tween/delay engine
│   └── utils.lua         # Helpers puri (clamp, lerp, deepcopy, etc.)
│
├── data/                 # Dati puri — YAML-like Lua tables, zero logica
│   ├── regions.lua       # Definizioni regioni mondo
│   ├── cards.lua         # Definizioni carte catastrofe
│   ├── synergies.lua     # Combo tra tipi di carte
│   ├── events.lua        # Eventi narrativi random
│   └── config.lua        # Costanti di bilanciamento (chaos, turni, heal rates)
│
├── systems/              # Logica di gioco — un file per dominio
│   ├── region_system.lua # Gestione regioni (danno, heal, collapse)
│   ├── card_system.lua   # Deck, mano, draw, play, discard
│   ├── chaos_system.lua  # Risorsa chaos (mana)
│   ├── synergy_system.lua# Rilevamento e applicazione sinergie
│   ├── humanity_system.lua# AI resilienza umana (heal, scudi, risposta)
│   ├── score_system.lua  # Punteggio e condizioni vittoria/sconfitta
│   ├── turn_system.lua   # Fasi del turno, sequencing
│   └── news_system.lua   # Generazione headlines e ticker
│
├── ui/                   # Rendering puro — zero logica di gioco
│   ├── theme.lua         # Colori, font, spacing — unica source of truth
│   ├── hud.lua           # Top bar, chaos, score, turno
│   ├── card_renderer.lua # Draw carte (mano, preview, animazioni)
│   ├── region_renderer.lua# Draw regioni (barre, stati, selezione)
│   ├── news_ticker.lua   # Ticker scorrevole breaking news
│   ├── particles.lua     # Effetti particellari (danno, collapse, combo)
│   ├── animations.lua    # Tween wrapper, screen shake, flash
│   └── screens/          # Schermate complete
│       ├── menu_screen.lua
│       ├── game_screen.lua
│       └── gameover_screen.lua
│
├── dlc/                  # Cartelle DLC — drop-in, autoloaded
│   └── README.md         # Guida per creare DLC
│
└── assets/               # Font, suoni, immagini
    └── (generati a runtime per ora)
```

## Come aggiungere un DLC

1. Crea una cartella in `dlc/`, es. `dlc/bioterror/`
2. Aggiungi un `init.lua` che restituisce una tabella con:
   - `cards` — nuove carte
   - `synergies` — nuove sinergie
   - `events` — nuovi eventi
   - `regions` — modifiche/nuove regioni (opzionale)
3. Il sistema carica automaticamente tutto al boot.

## Dipendenze

- LÖVE 11.4+
- Nessuna libreria esterna
