-- data/synergies.lua — Combinazioni sinergetiche tra tipi di carte
-- Quando giochi carte di tipi diversi nello stesso turno, si attivano bonus.
-- Solo dati.

return {
    {
        types = { "disease", "war" },
        name = "PESTILENZA BELLICA",
        multiplier = 1.5,
        bonus_damage = { stability = -5, economy = -3, health = -5 },
        desc = "La guerra accelera il contagio",
    },
    {
        types = { "economic", "social" },
        name = "RIVOLTA DEI POVERI",
        multiplier = 1.4,
        bonus_damage = { stability = -6, economy = -4 },
        desc = "Crisi economica scatena il caos",
    },
    {
        types = { "cyber", "economic" },
        name = "COLLASSO DIGITALE",
        multiplier = 1.3,
        bonus_damage = { economy = -6, stability = -3 },
        desc = "Hacking paralizza le borse",
    },
    {
        types = { "climate", "disease" },
        name = "ECO-PANDEMIA",
        multiplier = 1.4,
        bonus_damage = { health = -6, stability = -3 },
        desc = "Il clima crea nuove malattie",
    },
    {
        types = { "geopolitical", "economic" },
        name = "CRISI ENERGETICA",
        multiplier = 1.4,
        bonus_damage = { economy = -7, stability = -3 },
        desc = "Blocchi commerciali affamano l'economia",
    },
    {
        types = { "war", "geopolitical" },
        name = "GUERRA MONDIALE",
        multiplier = 1.6,
        bonus_damage = { stability = -8, economy = -5, health = -3 },
        desc = "Il conflitto si globalizza",
    },
    {
        types = { "social", "cyber" },
        name = "INFO-CAOS",
        multiplier = 1.3,
        bonus_damage = { stability = -7 },
        desc = "Disinformazione amplifica le rivolte",
    },
    {
        types = { "climate", "geopolitical" },
        name = "CLIMATE WARS",
        multiplier = 1.5,
        bonus_damage = { stability = -5, economy = -4, health = -3 },
        desc = "Risorse scarse = conflitto",
    },
    {
        types = { "disease", "social" },
        name = "PANICO SANITARIO",
        multiplier = 1.3,
        bonus_damage = { stability = -6, health = -4 },
        desc = "La paura e' piu' contagiosa del virus",
    },
    {
        types = { "war", "cyber" },
        name = "GUERRA IBRIDA",
        multiplier = 1.4,
        bonus_damage = { stability = -5, economy = -5 },
        desc = "Attacco su tutti i fronti",
    },
    {
        types = { "climate", "social" },
        name = "ECO-RIVOLTA",
        multiplier = 1.3,
        bonus_damage = { stability = -7, economy = -3 },
        desc = "Disastri naturali scatenano rivolte",
    },
}
