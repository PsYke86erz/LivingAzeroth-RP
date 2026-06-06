-- LA_Minimap.lua
-- Minimap-Button im Standard-Look (wie LibDBIcon / GuildDeathLog), ohne externe Lib.
-- Icon liegt DIREKT als Textur auf dem Button (keine Sub-Frames -> war vorher leer,
-- weil der Border das Child-Frame verdeckt hat). Eckige Minimaps werden unterstützt.

local ADDON, ns = ...

local btn

local MINIMAP_SHAPES = {
    ["ROUND"]                 = { true,  true,  true,  true  },
    ["SQUARE"]                = { false, false, false, false },
    ["CORNER-TOPLEFT"]        = { false, false, false, true  },
    ["CORNER-TOPRIGHT"]       = { false, false, true,  false },
    ["CORNER-BOTTOMLEFT"]     = { false, true,  false, false },
    ["CORNER-BOTTOMRIGHT"]    = { true,  false, false, false },
    ["SIDE-LEFT"]             = { false, true,  false, true  },
    ["SIDE-RIGHT"]            = { true,  false, true,  false },
    ["SIDE-TOP"]              = { false, false, true,  true  },
    ["SIDE-BOTTOM"]           = { true,  true,  false, false },
    ["TRICORNER-TOPLEFT"]     = { false, true,  true,  true  },
    ["TRICORNER-TOPRIGHT"]    = { true,  false, true,  true  },
    ["TRICORNER-BOTTOMLEFT"]  = { true,  true,  false, true  },
    ["TRICORNER-BOTTOMRIGHT"] = { true,  true,  true,  false },
}

local function updatePosition()
    local angle = math.rad(ns.cfg.minimapAngle or 215)
    local x, y, q = math.cos(angle), math.sin(angle), 1
    if x < 0 then q = q + 1 end
    if y > 0 then q = q + 2 end

    local shape = (GetMinimapShape and GetMinimapShape()) or "ROUND"
    local quadTable = MINIMAP_SHAPES[shape] or MINIMAP_SHAPES["ROUND"]
    local round = quadTable[q]

    local w = (Minimap:GetWidth()  / 2) + 5
    local h = (Minimap:GetHeight() / 2) + 5
    if round then
        local r = (w + h) / 2 - 8
        x, y = x * r, y * r
    else
        x = math.max(-w, math.min(x * math.sqrt(2) * w, w))
        y = math.max(-h, math.min(y * math.sqrt(2) * h, h))
    end

    btn:ClearAllPoints()
    btn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end
ns._updateMinimapPos = updatePosition

function ns:BuildMinimapButton()
    if btn then return end

    btn = CreateFrame("Button", "LivingAzeroth_MinimapButton", Minimap)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(8)
    btn:SetSize(31, 31)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")
    btn:SetMovable(true)

    -- Reihenfolge der Layer ist hier entscheidend, sonst bleibt der Button "leer":
    -- BACKGROUND (dunkler Hintergrund) -> ARTWORK (Icon) -> OVERLAY (Rand + Highlight)

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20)
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetPoint("CENTER", 0, 1)

    -- Icon direkt auf dem Button (Essen-Symbol, garantiert vorhandene Textur).
    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(19, 19)
    icon:SetTexture("Interface\\Icons\\INV_Misc_Food_15")
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    icon:SetPoint("CENTER", 0, 1)
    btn.icon = icon

    if btn.CreateMaskTexture then
        local mask = btn:CreateMaskTexture()
        mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask",
                        "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
    end

    -- Rahmen oben drüber
    local overlay = btn:CreateTexture(nil, "OVERLAY")
    overlay:SetSize(53, 53)
    overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    overlay:SetPoint("TOPLEFT")

    btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    -- Dezente Puls-Animation auf dem Icon (Textur-Animation, kein Sub-Frame nötig).
    local ag = icon:CreateAnimationGroup()
    ag:SetLooping("BOUNCE")
    local a = ag:CreateAnimation("Alpha")
    a:SetFromAlpha(1.0)
    a:SetToAlpha(0.8)
    a:SetDuration(1.4)
    a:SetSmoothing("IN_OUT")
    ag:Play()

    btn:SetScript("OnClick", function(_, mouseButton)
        if mouseButton == "RightButton" then ns:ToggleConfig() else ns:ToggleMenu() end
    end)

    btn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local scale = Minimap:GetEffectiveScale()
            local px, py = GetCursorPosition()
            px, py = px / scale, py / scale
            ns.cfg.minimapAngle = math.deg(math.atan2(py - my, px - mx))
            updatePosition()
        end)
    end)
    btn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("|cff66ccffLiving Azeroth|r")
        local s = ns.state
        GameTooltip:AddDoubleLine(ns.L.LBL_HUNGER..":",  ns.Round(s.hunger),  1,1,1, ns.NeedColor(s.hunger))
        GameTooltip:AddDoubleLine(ns.L.LBL_THIRST..":",  ns.Round(s.thirst),  1,1,1, ns.NeedColor(s.thirst))
        GameTooltip:AddDoubleLine(ns.L.LBL_FATIGUE..":", ns.Round(s.fatigue), 1,1,1, ns.NeedColor(s.fatigue))
        GameTooltip:AddDoubleLine(ns.L.LBL_STRESS..":",  ns.Round(s.stress),  1,1,1, ns.NeedColor(100 - s.stress))
        GameTooltip:AddDoubleLine(ns.L.LBL_MORALE..":",  ns.Round(s.morale) .. " (" .. ns:GetMoraleWord() .. ")", 1,1,1, ns.NeedColor(s.morale))
        if ns.GetWeight then
            local cat, col = ns:GetWeightCategory()
            GameTooltip:AddDoubleLine(ns.L.LBL_WEIGHT..":", ns:GetWeight().." kg ("..cat..")", 1,1,1, (col and col[1] or 1),(col and col[2] or 1),(col and col[3] or 1))
        end
        GameTooltip:AddDoubleLine(ns.L.LBL_PRESENCE..":",  s.presence)

        local depLines = ns.GetDependencyLines and ns:GetDependencyLines()
        if depLines and #depLines > 0 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(ns.L.TIP_DEPS, 0.9, 0.7, 0.4)
            for _, line in ipairs(depLines) do
                GameTooltip:AddLine("  " .. line, 0.9, 0.6, 0.5)
            end
        else
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(ns.L.TIP_NODEPS, 0.5, 0.8, 0.5)
        end

        local n = #ns:GetNearby()
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine((ns.L.TIP_NEARBY):format(n), 0.7, 0.7, 0.7)
        GameTooltip:AddLine(ns.L.TIP_CLICK, 0.5, 0.5, 0.5)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    updatePosition()
    if ns.cfg.minimapHide then btn:Hide() end
end

function ns:ToggleMinimapButton()
    if not btn then return end
    ns.cfg.minimapHide = not ns.cfg.minimapHide
    if ns.cfg.minimapHide then btn:Hide() else btn:Show() end
end
