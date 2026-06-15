# Bestiarium-Skizzen – UUID → Key Mapping (für Einbau)

## Welle 0.50 – Bosse (überschreiben bestehende Tafel; charlga/gahzrilla/thaurissan/eranikus = NEU verdrahten)
| UUID | Key |
|---|---|
| 6b92a776 | boss_vancleef |
| 98e7b62d | boss_herod |
| d2ccfe19 | boss_mograine |
| b3e21a1e | boss_whitemane |
| a7cef8c9 | boss_doan |
| 916ff3c9 | boss_rivendare |
| 9dc082de | boss_gandling |
| 5c6d7394 | boss_drakkisath |
| a0b6f917 | boss_thermaplugg |
| 54b3470b | boss_theradras |
| b0ce1f79 | boss_amnennar |
| 65d771b3 | boss_mutanus |
| 1f378d01 | boss_hogger |
| 8d055c8d | boss_charlga (NEU) |
| 409da6ae | boss_gahzrilla (NEU) |
| f660b515 | boss_thaurissan (NEU) |
| 5f3305eb | boss_eranikus (NEU) |

## Welle 0.50 – Clans (Archetyp teilt sich ggf. mehrere Stamm-Keys)
| UUID | Keys |
|---|---|
| 72e8c176 | troll_gurubashi, troll_bloodscalp, troll_skullsplitter |
| 21e09cdc | troll_hakkari |
| 669c9a5a | troll_sandfury |
| 1a13037a | troll_frostmane |
| 1046f901 | troll_amani, troll_mossflayer |
| b8360be1 | gnoll_riverpaw, gnoll_redridge, gnoll_mosshide, gnoll_shadowhide |
| 66de6bf7 | quilboar_razormane, quilboar_bristleback |
| b5ff870d | ogre_gordok |
| 31e21973 | murloc_bluegill |
| 8a154279 | human_syndicate |

## Welle 0.51 – Kleintiere (NEUE Einträge in LA_Bestiary_Critters.lua, vor generischem critter)
| UUID | Key | match (Bake prüft Kollisionen) |
|---|---|---|
| 5c2bac6e | crit_chicken | Huhn, Chicken, Henne, Küken |
| 6637bcfa | crit_cow | Kuh, Rind, Kalb, Cow |
| bfa48815 | crit_sheep | Schaf, Lamm, Widder, Sheep |
| 664e40e4 | crit_pig | Ferkel, Hausschwein, Schweinchen, Pig (NICHT bare "Schwein" -> Wildschwein-Kollision) |
| 51450f6e | crit_rabbit | Kaninchen, Hase, Häschen, Rabbit |
| 4235b34a | crit_frog | Frosch, Laubfrosch, Frog (NICHT "Kröte" -> Schildkröte) |
| 4d5d9334 | crit_deer | Hirsch, Reh, Rehkitz, Deer, Stag |
| a4585e13 | crit_squirrel | Eichhörnchen, Squirrel |

## Welle 0.51 – Neue Mobs (NEUE Einträge beim Bake)
| UUID | Key | Typ / Quelle | match (Bake: Kollisionen prüfen!) |
|---|---|---|---|
| e61f0c77 | boss_kamdeepfury | Humanoid (Dunkeleisenzwerg) · Sturmwind-Verlies | Deepfury, Tiefenzorn, Kam (dt. Name am Bake verifizieren) |
| 66e919c0 | boss_hamhock | Oger-Magier · Sturmwind-Verlies | Hamhock (dt. Name verifizieren) |
| 6fbcb921 | named_stitches | Untoter (Abscheulichkeit) · Dämmerwald, Abercrombie | Stitches + EXAKT "Kleiner" (NICHT als Substring -> Kollision mit Klein Timmy/Azimi!) |

# OFFEN: "Feuertreiber" – in keiner DB gefunden. User-Klärung nötig (Zone/Name). Vermutung: Feuerschlund-Oger?

## Welle 0.51 – Nachbesserung (Bake nach Ferry)
| UUID | Key | Aktion / match |
|---|---|---|
| c682b3d7 | boar | Familie überschreiben (alte Eber-Skizze war mies) |
| c4c2d4ad | skeleton | Familie überschreiben (alte zu verfault, jetzt saubere Knochen) |
| 81697647 | boss_bazthredd | NEU: Boss (Mensch · Defias) · Verlies | match: Thredd, Bazil |
| cec3f473 | boss_targorr | NEU: Boss (Ork · Blackrock) · Verlies | match: Targorr |
| 4c751b65 | boss_dextren | NEU: Boss (Mensch · Defias) · Verlies | match: Dextren |

## Welle 0.53 – Nachbesserung 2 (Bake nach Ferry)
| UUID | Key | Aktion |
|---|---|---|
| 81b1f4ea | ogre | Familie überschreiben (hässlich) |
| 271a66e4 | defias | Familie überschreiben (hässlich) |
| 931a1677 | zombie | Familie überschreiben (hässlich) |
| 20ae4207 | worm | NEUE Familie: family "Wurm (Bestie)", Typ Wildtier; match {Fleischfress, Nervenwurm, Schlundwurm, Made} (NICHT bare "Wurm" -> Frostwurm/Lindwurm=Drache!); + LEX; in LA_Bestiary_Critters.lua oder eigenes File. Fleischfressender Wurm -> worm |

## Welle 0.55 – Ghul-Skizze
| f47fecd9 | ghoul | Familie ueberschreiben (schoen widerlich) |

## Welle 0.56 – Wildtier-Fallback-Skizze
| 5c2530e2 | wildtier | Tafel-Skizze fuer generische Wildtier-Tafel (ersetzt unknown-Platzhalter) |
