-- LA_Bestiarium.lua  (v0.32 - Lexikon-Umbau)
-- Aus dem Bestiarium wird ein echtes Kreaturen-LEXIKON je Familie.
--   LINKE Seite : Inhaltsverzeichnis aller Familien (entdeckt = anklickbar,
--                 unentdeckt = "???"), scrollbar, mit Fortschrittszähler.
--   RECHTE Seite: voller Lexikon-Eintrag der gewählten Familie - Skizze +
--                 Klassifikation + in 3 Stufen gestaffelter Inhalt (Stufe 2/3
--                 erscheinen als "???", bis genug Wesen der Familie erlegt sind).
-- Kill-Zahlen werden je FAMILIE summiert (alle benannten Mobs einer Familie).
-- Familien ohne ausgeschriebenen Lexikon-Eintrag (ns.BESTIARY_LEX) fallen auf
-- die alte lore/attrs/study-Darstellung zurueck - so bleibt das Buch in jeder
-- Ausbau-Welle vollstaendig nutzbar.

local ADDON, ns = ...

local TEX = "Interface\\AddOns\\LivingAzeroth\\Textures\\LA_DiaryBook"
local BOOKFONT = "Interface\\AddOns\\LivingAzeroth\\Fonts\\LA_Book.ttf"
-- Sicherheitsnetz (0.34.2): Der WoW-Fontrenderer laedt manche an sich gueltigen
-- TTFs NICHT (LA_Book.ttf / "IM FELL English" faellt darunter): SetFont schlaegt
-- still fehl, und JEDES folgende SetText auf einem template-losen FontString wirft
-- "FontString:SetText(): Font not set". (Die Diary-Seiten ueberleben nur, weil sie
-- ueber CreateFontString(...,"GameFontHighlight") eine Fallback-Schrift erben.)
-- Einmal beim Laden testen; laedt LA_Book.ttf nicht, auf eine garantiert
-- vorhandene Schrift zurueckfallen -> Bestiarium bleibt lesbar statt Absturz.
-- Laedt die TTF doch, hat dieser Block keinen Effekt.
do
    local probe = UIParent:CreateFontString(nil, "OVERLAY")
    pcall(probe.SetFont, probe, BOOKFONT, 15, "")
    if not probe:GetFont() then
        BOOKFONT = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
    end
end
local FRAME_W, FRAME_H = 880, 460
local INK       = { 0.24, 0.15, 0.06 }
local INK_FADED = { 0.46, 0.33, 0.18 }

local L_PAGE = { x =  72, y = -70, w = 320, h = 318 }
local R_PAGE = { x = 484, y = -64, w = 308, h = 326 }
local PLATE  = 92
local ROW_H  = 18

local frame
local tocScroll, tocContent, countFS, titleFS
local picFrame, picture, nameFS, latinFS, classFS
local entryScroll, entryContent, entryFS, discFS, emptyFS

local stats = {}        -- [familyKey] = { kills, count, firstDay, firstZone, lastLevel }
local npcsByFam = {}    -- [familyKey] = Liste einzelner verzeichneter Wesen (Name/Fund/Kills)
local famList = {}      -- alle Familien { key, name } (dedupliziert, alphabetisch)
local discList = {}     -- entdeckte Familien (alphabetisch)
local selKey            -- aktuelle Auswahl: "fam:<key>" oder "npc:<id>"
local rowPool = {}

local function inkHex(c) return ("|cff%02x%02x%02x"):format(c[1]*255, c[2]*255, c[3]*255) end
local function ink(s)   return inkHex(INK) .. (s or "") .. "|r" end
local function faded(s)  return inkHex(INK_FADED) .. (s or "") .. "|r" end
local function sec(t)    return ink(t) end
local function kv(l, v)  return faded(l .. ": ") .. ink(v or "") end

-- WoW-Buch-/Blätter-Sound (mit Fallbacks, je nach Client)
local function playFlip()
    if not PlaySound then return end
    local k = SOUNDKIT or {}
    local id = k.IG_ABILITY_PAGE_TURN or k.IG_SPELLBOOK_OPEN or k.IG_QUEST_LIST_OPEN or k.IG_QUEST_LOG_OPEN
    if id then pcall(PlaySound, id) end
end

-- Große Tafel-Ansicht beim Klick auf das Bild
local zoomFrame
local function buildZoom()
    if zoomFrame then return zoomFrame end
    local z = CreateFrame("Frame", "LivingAzeroth_BestiaryZoom", UIParent)
    z:SetFrameStrata("FULLSCREEN_DIALOG"); z:SetAllPoints(UIParent)
    z:EnableMouse(true); z:Hide()
    local dim = z:CreateTexture(nil, "BACKGROUND"); dim:SetAllPoints(); dim:SetColorTexture(0, 0, 0, 0.65)
    local SZ = 512
    local plate = CreateFrame("Frame", nil, z); plate:SetSize(SZ + 28, SZ + 70); plate:SetPoint("CENTER")
    local pbg = plate:CreateTexture(nil, "BACKGROUND"); pbg:SetAllPoints(); pbg:SetColorTexture(0.937, 0.902, 0.816, 1)
    z.pic = plate:CreateTexture(nil, "ARTWORK"); z.pic:SetSize(SZ, SZ); z.pic:SetPoint("TOP", 0, -14)
    z.name = plate:CreateFontString(nil, "OVERLAY"); z.name:SetFont(BOOKFONT, 22, "")
    z.name:SetPoint("BOTTOM", 0, 22); z.name:SetTextColor(INK[1], INK[2], INK[3])
    local hint = plate:CreateFontString(nil, "OVERLAY"); hint:SetFont(BOOKFONT, 11, "")
    hint:SetPoint("BOTTOM", 0, 6); hint:SetTextColor(INK_FADED[1], INK_FADED[2], INK_FADED[3])
    hint:SetText("(klicken zum Schließen)")
    z:SetScript("OnMouseUp", function(self) playFlip(); self:Hide() end)
    zoomFrame = z
    return z
end
function ns._BestiaryZoom(tex, name)
    if not tex then return end
    local z = buildZoom()
    z.pic:SetTexture(tex); z.name:SetText(name or "")
    playFlip(); z:Show()
end

-- rec -> Familienschluessel (Gattung > Kreaturtyp-Fallback). Sonst "unknown".
local function famKeyOf(rec)
    local k = (ns.BestiaryResolveKey and ns:BestiaryResolveKey(rec)) or rec.fam
    return k or "unknown"
end

----------------------------------------------------------------------
-- DATEN: pro Familie aggregieren (Kills summieren, Erstfund merken).
----------------------------------------------------------------------
local function collect()
    stats = {}; npcsByFam = {}
    local d = LivingAzerothCharDB and LivingAzerothCharDB.bestiary
    if d then
        for id, rec in pairs(d) do
            local key = famKeyOf(rec)
            local s = stats[key]
            if not s then s = { kills = 0, count = 0 }; stats[key] = s end
            s.kills = s.kills + (rec.count or 0)
            s.count = s.count + 1
            local fd = rec.firstDay or 1
            if not s.firstDay or fd < s.firstDay then s.firstDay = fd; s.firstZone = rec.firstZone end
            if rec.lastLevel and (not s.lastLevel or rec.lastLevel > s.lastLevel) then s.lastLevel = rec.lastLevel end
            local lst = npcsByFam[key]; if not lst then lst = {}; npcsByFam[key] = lst end
            lst[#lst + 1] = { id = id, name = rec.name or id, kills = rec.count or 0,
                              firstDay = rec.firstDay or 1, firstZone = rec.firstZone or "?", lastLevel = rec.lastLevel }
        end
    end

    -- vollstaendige Familienliste (dedupliziert) + ggf. "Unbekannt"-Sammeleintrag
    famList = {}
    local seen = {}
    for _, e in ipairs(ns.BESTIARY or {}) do
        if e.key and not seen[e.key] then
            seen[e.key] = true
            famList[#famList + 1] = { key = e.key, name = e.name or e.key }
        end
    end
    if stats["unknown"] and not seen["unknown"] then
        local u = ns.BESTIARY_UNKNOWN
        famList[#famList + 1] = { key = "unknown", name = (u and u.name) or "Unbekannte Wesen" }
    end
    table.sort(famList, function(a, b) return (a.name or "") < (b.name or "") end)

    discList = {}
    for _, f in ipairs(famList) do if stats[f.key] then discList[#discList + 1] = f end end
    for _, lst in pairs(npcsByFam) do
        table.sort(lst, function(a, b) return (a.name or "") < (b.name or "") end)
    end

    -- Auswahl gueltig halten ("fam:<key>" oder "npc:<id>")
    local function valid()
        if not selKey then return false end
        local kind, id = selKey:match("^(%a+):(.+)$")
        if kind == "page" then return true end
        if kind == "fam" then return stats[id] ~= nil end
        if kind == "npc" then
            for _, lst in pairs(npcsByFam) do for _, n in ipairs(lst) do if n.id == id then return true end end end
        end
        return false
    end
    if not valid() then selKey = discList[1] and ("fam:" .. discList[1].key) or nil end
end

----------------------------------------------------------------------
-- LINKE SEITE: Inhaltsverzeichnis (Pool aus klickbaren Zeilen).
----------------------------------------------------------------------
local function acquireRow(i)
    local r = rowPool[i]
    if not r then
        r = CreateFrame("Button", nil, tocContent)
        r:SetSize(L_PAGE.w - 18, ROW_H)
        r.fs = r:CreateFontString(nil, "OVERLAY")
        r.fs:SetFont(BOOKFONT, 15, "")
        r.fs:SetPoint("LEFT", 4, 0)
        r.fs:SetJustifyH("LEFT")
        local hl = r:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints(); hl:SetColorTexture(INK[1], INK[2], INK[3], 0.10)
        r:SetScript("OnClick", function(self)
            if self.key then playFlip(); selKey = self.key; ns._BestiaryRender() end
        end)
        rowPool[i] = r
    end
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", tocContent, "TOPLEFT", 0, -(i - 1) * ROW_H)
    r.fs:ClearAllPoints(); r.fs:SetPoint("LEFT", 4, 0)
    r.fs:SetFont(BOOKFONT, 15, ""); r.fs:SetJustifyH("LEFT")
    r:Show()
    return r
end

local function dailyPick()
    local pool = {}
    for _, lst in pairs(npcsByFam) do for _, n in ipairs(lst) do pool[#pool+1] = { k = "npc:" .. n.id, n = n.name } end end
    if #pool == 0 then for _, f in ipairs(discList) do pool[#pool+1] = { k = "fam:" .. f.key, n = f.name } end end
    if #pool == 0 then return nil end
    table.sort(pool, function(a, b) return a.k < b.k end)
    local yday = (date and tonumber(date("%j"))) or 1
    local pick = pool[(yday % #pool) + 1]
    return pick.k, pick.n
end

local function buildBilanz()
    local d = LivingAzerothCharDB and LivingAzerothCharDB.bestiary or {}
    local totalRec, totalKills = 0, 0
    local erz, erzPct, hardest, hardHit, deadliest, deadL = nil, 101, nil, 0, nil, 0
    local zones = {}
    for id, rec in pairs(d) do
        totalRec = totalRec + 1
        totalKills = totalKills + (rec.count or 0)
        if rec.lowPct and rec.lowPct < erzPct then erzPct = rec.lowPct; erz = rec.name or id end
        if rec.maxHit and rec.maxHit > hardHit then hardHit = rec.maxHit; hardest = rec.name or id end
        if (rec.count or 0) > 0 and rec.lastLevel and rec.lastLevel > deadL then deadL = rec.lastLevel; deadliest = rec.name or id end
        if rec.zones then for z in pairs(rec.zones) do zones[z] = true end end
        if rec.firstZone and rec.firstZone ~= "?" then zones[rec.firstZone] = true end
    end
    local zc = 0; for _ in pairs(zones) do zc = zc + 1 end
    local born = LivingAzerothCharDB and LivingAzerothCharDB.stats and LivingAzerothCharDB.stats.born
    local days = born and (math.floor((time() - born) / 86400) + 1) or nil
    local pct = (#famList > 0) and math.floor(#discList / #famList * 100 + 0.5) or 0
    local t = {}
    t[#t+1] = sec("Sammlung")
    t[#t+1] = kv("Gattungen entdeckt", ("%d / %d  (%d%%)"):format(#discList, #famList, pct))
    t[#t+1] = kv("Wesen verzeichnet", totalRec)
    t[#t+1] = kv("Erlegungen gesamt", totalKills)
    t[#t+1] = ""
    t[#t+1] = sec("Höhepunkte")
    local erzText
    if erz then erzText = erz .. ("  (ließ dich auf %d%% sinken)"):format(erzPct)
    elseif hardest then erzText = hardest .. ("  (härtester Treffer: %d)"):format(hardHit)
    else erzText = "—" end
    t[#t+1] = kv("Erzfeind", erzText)
    t[#t+1] = kv("Gefährlichste Beute", deadliest and (deadliest .. "  (Stufe ~" .. deadL .. ")") or "—")
    t[#t+1] = kv("Zonen bereist", zc)
    if days then t[#t+1] = kv("Tage im Felde", days) end
    t[#t+1] = ""
    t[#t+1] = sec("Trophäen")
    local g, ki, st3 = 0, 0, false
    if ns.BestiaryProgress then g, ki, st3 = ns:BestiaryProgress() end
    local function tier(val, tiers)
        local best, nxt
        for _, x in ipairs(tiers) do
            if val >= x then best = x elseif not nxt then nxt = x end
        end
        return best, nxt
    end
    local gBest, gNext = tier(g,  {10, 25, 50})
    local kBest, kNext = tier(ki, {100, 500, 1000})
    local any = false
    if gBest then any = true
        t[#t+1] = ink("» Gattungen entdeckt: " .. gBest) .. (gNext and faded(("   (nächstes Ziel: %d)"):format(gNext)) or faded("   (Maximum!)"))
    end
    if kBest then any = true
        t[#t+1] = ink("» Erlegungen: " .. kBest) .. (kNext and faded(("   (nächstes Ziel: %d)"):format(kNext)) or faded("   (Maximum!)"))
    end
    if st3 then any = true; t[#t+1] = ink("» Erste Gattung vollständig erforscht") end
    if not any then t[#t+1] = faded("Noch keine – erlege Wesen und entdecke neue Gattungen.") end
    return table.concat(t, "\n")
end

local HEADFONT = "Fonts\\MORPHEUS.TTF"
local function styleSpecial(r)
    r.fs:ClearAllPoints(); r.fs:SetPoint("LEFT", 4, 0); r.fs:SetPoint("RIGHT", -4, 0)
    r.fs:SetJustifyH("CENTER"); r.fs:SetFont(HEADFONT, 14, "")
end
local function renderTOC()
    local i = 0
    -- Spezialseiten: zentriert, eigene Titelschrift, oben im Buch
    i = i + 1
    local rb = acquireRow(i); rb.key = "page:bilanz"; rb:EnableMouse(true); styleSpecial(rb)
    rb.fs:SetText((rb.key == selKey) and ink("Forscher-Bilanz") or faded("Forscher-Bilanz"))
    local dKey = dailyPick()
    if dKey then
        i = i + 1
        local rd = acquireRow(i); rd.key = dKey; rd:EnableMouse(true); styleSpecial(rd)
        rd.fs:SetText((rd.key == selKey) and ink("Eintrag des Tages") or faded("Eintrag des Tages"))
    end
    i = i + 1
    local rsep = acquireRow(i); rsep.key = nil; rsep:EnableMouse(false)
    rsep.fs:ClearAllPoints(); rsep.fs:SetPoint("LEFT", 4, 0); rsep.fs:SetPoint("RIGHT", -4, 0); rsep.fs:SetJustifyH("CENTER")
    rsep.fs:SetText(faded("—  Kreaturen  —"))
    for _, f in ipairs(discList) do
        i = i + 1
        local r = acquireRow(i)
        r.key = "fam:" .. f.key
        r:EnableMouse(true)
        local mark = (r.key == selKey) and faded("» ") or "  "
        local lst = npcsByFam[f.key]
        local cnt = lst and #lst or 0
        r.fs:SetText(mark .. ink(f.name) .. (cnt > 0 and faded("  (" .. cnt .. ")") or ""))
        if lst then
            for _, npc in ipairs(lst) do
                i = i + 1
                local rr = acquireRow(i)
                rr.key = "npc:" .. npc.id
                rr:EnableMouse(true)
                local m2 = (rr.key == selKey) and faded("» ") or "   "
                rr.fs:SetText("    " .. m2 .. ink(npc.name) .. (((npc.kills or 0) == 0) and faded("  · ungejagt") or ""))
            end
        end
    end
    local undisc = #famList - #discList
    for _ = 1, undisc do
        i = i + 1
        local r = acquireRow(i)
        r.key = nil
        r:EnableMouse(false)
        r.fs:SetText(faded("   ???"))
    end
    for j = i + 1, #rowPool do rowPool[j]:Hide() end
    tocContent:SetHeight(math.max(1, i * ROW_H))
    local _pct = (#famList > 0) and math.floor(#discList / #famList * 100 + 0.5) or 0
    countFS:SetText(faded(("entdeckt: %d / %d Familien · %d%%"):format(#discList, #famList, _pct)))
end

----------------------------------------------------------------------
-- RECHTE SEITE: voller Lexikon-Eintrag der gewaehlten Familie.
----------------------------------------------------------------------
local function lockedLine(kills, targetTier)
    local need = ns.LEX_TIERS and ns.LEX_TIERS[targetTier]
    if need then
        local rem = need - kills
        if rem < 1 then rem = 1 end
        return faded(("???  (noch %d erlegen, um mehr zu erfahren)"):format(rem))
    end
    return faded("???")
end

local function buildLexBody(key, kills)
    local L = ns.BESTIARY_LEX[key]
    local stage = (ns.LexStage and ns:LexStage(kills)) or 1
    local t = {}
    t[#t+1] = sec("Erscheinung & Verbreitung")
    t[#t+1] = kv("Aussehen", L.appearance)
    t[#t+1] = kv("Verbreitung", L.distribution)
    t[#t+1] = ""
    t[#t+1] = sec("Wesen & Gefahr")
    if stage >= 2 then
        t[#t+1] = kv("Verhalten", L.behavior)
        t[#t+1] = kv("Stärken", L.strengths)
        t[#t+1] = kv("Schwächen", L.weaknesses)
        t[#t+1] = kv("Gefahr", L.danger)
    else
        t[#t+1] = lockedLine(kills, 2)
    end
    t[#t+1] = ""
    t[#t+1] = sec("Herkunft & Chronik")
    if stage >= 3 then
        t[#t+1] = kv("Herkunft", L.origin)
        t[#t+1] = kv("Geschichte", L.history)
    else
        t[#t+1] = lockedLine(kills, 3)
    end
    return table.concat(t, "\n")
end

-- Fallback fuer Familien ohne ausgeschriebenen Lexikon-Eintrag (alte Darstellung).
local function buildLegacyBody(key, tmpl, kills)
    local unlocked = (ns.BestiaryUnlocked and ns:BestiaryUnlocked(kills)) or 1
    local t = { ink(tmpl.lore or "") }
    local study = ns.BESTIARY_STUDY and ns.BESTIARY_STUDY[key]
    local shown = unlocked - 1
    if study and shown > 0 then
        t[#t+1] = ""; t[#t+1] = sec("Was die Chroniken berichten")
        for i = 1, math.min(shown, #study) do t[#t+1] = ink("» " .. study[i]) end
    end
    if tmpl.attrs and #tmpl.attrs > 0 then
        local showAttrs = math.min(#tmpl.attrs, 1 + unlocked)
        t[#t+1] = ""; t[#t+1] = sec("Aus den Feldnotizen")
        for i, a in ipairs(tmpl.attrs) do
            if i <= showAttrs then t[#t+1] = faded("   " .. a[1] .. " — ") .. ink(a[2])
            else t[#t+1] = faded("   " .. a[1] .. " — ???") end
        end
    end
    local nextT = ns.BestiaryNextThreshold and ns:BestiaryNextThreshold(kills)
    t[#t+1] = ""
    t[#t+1] = nextT and faded(("(noch %d erlegen, um mehr zu erfahren)"):format(nextT - kills))
                     or faded("(vollständig erforscht)")
    return table.concat(t, "\n")
end

-- Forscher-Block: NUR was der Spieler selbst erlebt hat – gesehene Orte + im
-- Kampf beobachtete Fähigkeiten dieses konkreten Wesens (aus dem CharDB-Record).
local function npcObsBlock(npc)
    local d = LivingAzerothCharDB and LivingAzerothCharDB.bestiary
    local rec = d and npc and d[npc.id]
    local function keys(t) local o = {} if t then for k in pairs(t) do o[#o+1] = k end end table.sort(o) return o end
    local zones = keys(rec and rec.zones)
    local abil  = keys(rec and rec.abilities)
    local t = {}
    t[#t+1] = sec("Eigene Beobachtungen")
    t[#t+1] = kv("Gesehen in", (#zones > 0) and table.concat(zones, ", ") or ((npc and npc.firstZone) or "?"))
    t[#t+1] = kv("Fähigkeiten", (#abil > 0) and table.concat(abil, ", ") or "— noch keine beobachtet")
    return table.concat(t, "\n")
end

local function renderEntry()
    if not selKey then
        picFrame:Hide(); nameFS:SetText(""); latinFS:SetText(""); classFS:SetText("")
        entryFS:SetText(""); discFS:SetText(""); emptyFS:Show()
        return
    end
    emptyFS:Hide(); picFrame:Show()

    local kind, id = selKey:match("^(%a+):(.+)$")
    if kind == "page" and id == "bilanz" then
        picFrame:Hide()
        nameFS:SetText(ink("Forscher-Bilanz"))
        latinFS:SetText(faded("Memoranda Naturalistae"))
        classFS:SetText(faded("Bilanz deiner Feldforschung"))
        entryFS:SetText(buildBilanz())
        if entryContent then entryContent:SetHeight((entryFS:GetStringHeight() or 120) + 12) end
        if entryScroll then entryScroll:SetVerticalScroll(0) end
        discFS:SetText("")
        return
    end
    local famKey, npc
    if kind == "npc" then
        for fk, lst in pairs(npcsByFam) do
            for _, n in ipairs(lst) do if n.id == id then npc = n; famKey = fk; break end end
            if npc then break end
        end
    end
    famKey = famKey or id

    local s     = stats[famKey] or { kills = 0 }
    local kills = s.kills or 0       -- Lexikon-Wissen wird je FAMILIE freigeschaltet
    local tmpl  = ns:BestiaryTemplate(famKey)
    local lex   = ns.BESTIARY_LEX and ns.BESTIARY_LEX[famKey]

    picture:SetTexture(tmpl.tex)
    picFrame.curTex = tmpl.tex
    picFrame.curName = (npc and npc.name) or tmpl.name or famKey
    nameFS:SetText(ink(npc and npc.name or (tmpl.name or famKey)))
    latinFS:SetText(faded(tmpl.latin or ""))
    -- Benannter Mob mit echtem Titel aus der DB? Dann zeigt er SEINE Rolle, nicht den Familienbrei.
    local npcTitle = npc and ns.CREATURE_INFO and ns.CREATURE_INFO[npc.id]
    classFS:SetText(faded(npcTitle or (lex and lex.classification) or (tmpl.family or "")))

    local body = lex and buildLexBody(famKey, kills) or buildLegacyBody(famKey, tmpl, kills)
    if npc then
        body = npcObsBlock(npc) .. "\n\n" .. faded("— Zur Familie —") .. "\n" .. body
    end
    entryFS:SetText(body)
    if entryContent then entryContent:SetHeight((entryFS:GetStringHeight() or 120) + 12) end
    if entryScroll then entryScroll:SetVerticalScroll(0) end

    local footer
    if npc then
        local lvl = npc.lastLevel and ("  ·  Stufe ~" .. npc.lastLevel) or ""
        local kc  = (npc.kills > 0) and ("  ·  erlegt: " .. npc.kills .. "x") or ""
        footer = ("Erstmals gesichtet: Tag %d, %s%s%s"):format(npc.firstDay or 1, npc.firstZone or "?", lvl, kc)
    else
        local lvl = s.lastLevel and ("  ·  Stufe ~" .. s.lastLevel) or ""
        local kc  = (kills > 0) and ("  ·  erlegt: " .. kills .. "x") or ""
        local cnt = (s.count and s.count > 1) and ("  ·  " .. s.count .. " verzeichnet") or ""
        footer = ("Familie · Tag %d, %s%s%s%s"):format(s.firstDay or 1, s.firstZone or "?", lvl, kc, cnt)
    end
    discFS:SetText(faded(footer))
end

-- von der TOC-Klick-Closure aufgerufen
function ns._BestiaryRender()
    renderTOC(); renderEntry()
end

----------------------------------------------------------------------
-- AUFBAU
----------------------------------------------------------------------
local function build()
    if frame then return frame end
    frame = CreateFrame("Frame", "LivingAzeroth_Bestiary", UIParent)
    frame:SetSize(FRAME_W, FRAME_H)
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true); frame:EnableMouse(true); frame:RegisterForDrag("LeftButton")
    frame:SetClampedToScreen(true); frame:Hide()

    local pos = LivingAzerothDB and LivingAzerothDB.bestiaryPos
    if pos and pos.point then
        frame:SetPoint(pos.point, UIParent, pos.point, pos.x or 0, pos.y or 0)
    else
        frame:SetPoint("CENTER", 0, 20)
    end
    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, _, x, y = self:GetPoint()
        if LivingAzerothDB then LivingAzerothDB.bestiaryPos = { point = point, x = x, y = y } end
    end)

    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(); bg:SetTexture(TEX)

    -- LINKE SEITE: Titel + Zähler + Verzeichnis ----------------------
    titleFS = frame:CreateFontString(nil, "OVERLAY")
    titleFS:SetFont("Fonts\\MORPHEUS.TTF", 18, "")
    titleFS:SetPoint("TOP", frame, "TOPLEFT", L_PAGE.x + L_PAGE.w / 2, -24)
    titleFS:SetTextColor(INK_FADED[1], INK_FADED[2], INK_FADED[3])
    titleFS:SetText("Bestiarium")
    local uline = frame:CreateTexture(nil, "OVERLAY")
    uline:SetColorTexture(INK_FADED[1], INK_FADED[2], INK_FADED[3], 0.45)
    uline:SetSize(150, 1); uline:SetPoint("TOP", titleFS, "BOTTOM", 0, -2)

    countFS = frame:CreateFontString(nil, "OVERLAY")
    countFS:SetFont(BOOKFONT, 13, "")
    countFS:SetPoint("TOP", titleFS, "BOTTOM", 0, -8)

    tocScroll = CreateFrame("ScrollFrame", nil, frame)
    tocScroll:SetPoint("TOPLEFT", frame, "TOPLEFT", L_PAGE.x, L_PAGE.y)
    tocScroll:SetSize(L_PAGE.w, L_PAGE.h - 16)
    tocScroll:EnableMouseWheel(true)
    tocContent = CreateFrame("Frame", nil, tocScroll)
    tocContent:SetSize(L_PAGE.w, 10)
    tocScroll:SetScrollChild(tocContent)
    tocScroll:SetScript("OnMouseWheel", function(self, delta)
        local maxs = math.max(0, tocContent:GetHeight() - self:GetHeight())
        local v = math.min(maxs, math.max(0, self:GetVerticalScroll() - delta * ROW_H * 2))
        self:SetVerticalScroll(v)
    end)

    -- RECHTE SEITE: Skizze + Kopf + Eintrag --------------------------
    picFrame = CreateFrame("Frame", nil, frame)
    picFrame:SetSize(PLATE, PLATE)
    picFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", R_PAGE.x, R_PAGE.y)
    local function frameEdges(parent, inset, alpha, thick)
        for _, sd in ipairs({ {"TOPLEFT","TOPRIGHT",1}, {"BOTTOMLEFT","BOTTOMRIGHT",1},
                              {"TOPLEFT","BOTTOMLEFT",0}, {"TOPRIGHT","BOTTOMRIGHT",0} }) do
            local edge = parent:CreateTexture(nil, "OVERLAY")
            edge:SetColorTexture(INK[1], INK[2], INK[3], alpha)
            edge:SetPoint(sd[1], inset, sd[1]:find("TOP") and -inset or inset)
            edge:SetPoint(sd[2], -inset, sd[2]:find("TOP") and -inset or inset)
            if sd[3] == 1 then edge:SetHeight(thick) else edge:SetWidth(thick) end
        end
    end
    frameEdges(picFrame, 0, 0.6, 2)
    frameEdges(picFrame, 4, 0.3, 1)
    picture = picFrame:CreateTexture(nil, "ARTWORK")
    picture:SetPoint("TOPLEFT", 6, -6); picture:SetPoint("BOTTOMRIGHT", -6, 6)
    picFrame:EnableMouse(true)
    picFrame:SetScript("OnMouseUp", function(self)
        if self.curTex then ns._BestiaryZoom(self.curTex, self.curName) end
    end)

    nameFS = frame:CreateFontString(nil, "OVERLAY")
    nameFS:SetFont(BOOKFONT, 19, "")
    nameFS:SetPoint("TOPLEFT", picFrame, "TOPRIGHT", 12, -6)
    nameFS:SetWidth(R_PAGE.w - PLATE - 14); nameFS:SetJustifyH("LEFT")

    latinFS = frame:CreateFontString(nil, "OVERLAY")
    latinFS:SetFont(BOOKFONT, 12, "")
    latinFS:SetPoint("TOPLEFT", nameFS, "BOTTOMLEFT", 0, -3)
    latinFS:SetWidth(R_PAGE.w - PLATE - 14); latinFS:SetJustifyH("LEFT")

    classFS = frame:CreateFontString(nil, "OVERLAY")
    classFS:SetFont(BOOKFONT, 12, "")
    classFS:SetPoint("TOPLEFT", latinFS, "BOTTOMLEFT", 0, -4)
    classFS:SetWidth(R_PAGE.w - PLATE - 14); classFS:SetJustifyH("LEFT")
    classFS:SetWordWrap(true)

    entryScroll = CreateFrame("ScrollFrame", nil, frame)
    entryScroll:SetPoint("TOPLEFT", frame, "TOPLEFT", R_PAGE.x, R_PAGE.y - (PLATE + 14))
    entryScroll:SetSize(R_PAGE.w, R_PAGE.h - (PLATE + 14) - 26)
    entryScroll:EnableMouseWheel(true)
    entryContent = CreateFrame("Frame", nil, entryScroll)
    entryContent:SetSize(R_PAGE.w, 10)
    entryScroll:SetScrollChild(entryContent)
    entryFS = entryContent:CreateFontString(nil, "OVERLAY")
    entryFS:SetFont(BOOKFONT, 12, "")
    entryFS:SetShadowColor(0, 0, 0, 0); entryFS:SetSpacing(2)
    entryFS:SetPoint("TOPLEFT", 0, 0); entryFS:SetWidth(R_PAGE.w)
    entryFS:SetJustifyH("LEFT"); entryFS:SetJustifyV("TOP"); entryFS:SetWordWrap(true)
    entryScroll:SetScript("OnMouseWheel", function(self, delta)
        local maxs = math.max(0, entryContent:GetHeight() - self:GetHeight())
        local v = math.min(maxs, math.max(0, self:GetVerticalScroll() - delta * 24))
        self:SetVerticalScroll(v)
    end)

    discFS = frame:CreateFontString(nil, "OVERLAY")
    discFS:SetFont(BOOKFONT, 12, "")
    discFS:SetPoint("TOPLEFT", frame, "TOPLEFT", R_PAGE.x, R_PAGE.y - (R_PAGE.h - 14))
    discFS:SetWidth(R_PAGE.w); discFS:SetJustifyH("LEFT"); discFS:SetWordWrap(true)

    emptyFS = frame:CreateFontString(nil, "OVERLAY")
    emptyFS:SetFont(BOOKFONT, 16, "")
    emptyFS:SetPoint("CENTER", R_PAGE.x - FRAME_W/2 + R_PAGE.w/2, 0); emptyFS:SetWidth(R_PAGE.w)
    emptyFS:SetJustifyH("CENTER")
    emptyFS:SetTextColor(INK_FADED[1], INK_FADED[2], INK_FADED[3])
    emptyFS:SetText("Noch keine Familie entdeckt.\nBegegne den Kreaturen Azeroths - sie tragen sich selbst ein.")
    emptyFS:Hide()

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -10, -10)
    close:SetScript("OnClick", function() frame:Hide() end)

    table.insert(UISpecialFrames, "LivingAzeroth_Bestiary")
    return frame
end

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------
function ns:ToggleBestiary()
    build()
    if frame:IsShown() then
        frame:Hide()
    else
        collect()
        ns._BestiaryRender()
        playFlip()
        frame:Show()
    end
end

function ns:RefreshBestiary()
    if not frame or not frame:IsShown() then return end
    collect()
    ns._BestiaryRender()
end
