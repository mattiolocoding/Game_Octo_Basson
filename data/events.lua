-- data/events.lua — Headlines e eventi narrativi
-- Solo stringhe e dati. {region} viene sostituito a runtime.

local M = {}

-- Headlines per il ticker dopo una carta giocata
M.headlines = {
    "BREAKING: Situazione critica in {region}",
    "ALERT: {region} in stato d'emergenza",
    "LIVE: Caos totale in {region}",
    "FLASH: Crollo della stabilita' in {region}",
    "URGENTE: Panico tra la popolazione di {region}",
    "DIRETTA: Situazione fuori controllo in {region}",
    "ESCLUSIVO: Leader mondiali in panico",
    "ULTIMA ORA: Sistemi sanitari al collasso in {region}",
    "BREAKING: Evacuazione di massa in {region}",
    "FLASH: Mercati in caduta libera",
    "LIVE: Proteste violente in {region}",
    "ALERT: Blackout totale in {region}",
}

-- Headlines specifiche per tipo di carta
M.type_headlines = {
    disease = {
        "OMS: nuova pandemia dichiarata",
        "Ospedali al collasso in {region}",
        "Quarantena totale in {region}",
    },
    war = {
        "Esplosioni nella capitale di {region}",
        "Truppe mobilitate in {region}",
        "Consiglio di Sicurezza ONU in sessione d'emergenza",
    },
    economic = {
        "Borse crollano: -15% in apertura",
        "Banca centrale di {region} in emergenza",
        "Coda ai bancomat in {region}",
    },
    cyber = {
        "Attacco hacker colpisce {region}",
        "Internet down in {region}",
        "Dati sensibili di milioni esposti",
    },
    climate = {
        "Stato di calamita' in {region}",
        "Temperature record in {region}",
        "Migliaia di sfollati in {region}",
    },
    social = {
        "Scontri in piazza in {region}",
        "Coprifuoco imposto in {region}",
        "Ondata migratoria verso {region}",
    },
    geopolitical = {
        "Tensione diplomatica alle stelle",
        "Embargo imposto su {region}",
        "Portaerei dispiegate nello stretto",
    },
}

-- Risposte dell'umanita' basate sull'indice globale
M.humanity_responses = {
    { threshold = 70, text = "L'umanita' risponde con calma. Tutto sotto controllo.", icon = "OK" },
    { threshold = 55, text = "Crescono le preoccupazioni. Riunioni d'emergenza.", icon = "!!" },
    { threshold = 40, text = "Panico diffuso. Governi in difficolta'.", icon = "!!" },
    { threshold = 25, text = "Ordine sociale in frantumi. Sopravvivenza.", icon = "XX" },
    { threshold = 10, text = "Collasso imminente. L'umanita' e' sull'orlo.", icon = "XX" },
    { threshold = 0,  text = "GAME OVER per l'umanita'.", icon = "!!" },
}

return M
