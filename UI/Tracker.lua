local addonName, Lura = ...
Lura.Tracker = {}

local Config = Lura.Config
local currentSlot = 1
local symbolTextures = {}

local frame = CreateFrame("Frame", "LuraMatchmakerFrame", UIParent)
frame:SetSize(Config.RADIUS * 2, Config.RADIUS * 2)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
frame:SetFrameStrata("MEDIUM")
frame:Hide()

frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)

frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local cx, cy = self:GetCenter()
    if cx and cy then
        local scale = self:GetScale()
        
        -- FIX: Convert the frame's local scaled coordinates into 
        -- scale-independent UIParent coordinates before saving.
        LuraMatchmakerDB.posX = cx * scale
        LuraMatchmakerDB.posY = cy * scale
        
        self:ClearAllPoints()
        -- Now dividing by the scale works perfectly, keeping it exactly under your mouse
        self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", LuraMatchmakerDB.posX / scale, LuraMatchmakerDB.posY / scale)
    end
end)

local bg = frame:CreateTexture(nil, "BACKGROUND")
bg:SetColorTexture(0.05, 0.05, 0.05, 0.7)
bg:SetAllPoints(frame)
local bgMask = frame:CreateMaskTexture()
bgMask:SetTexture(Config.CIRCLE_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
bgMask:SetAllPoints(bg)
bg:AddMaskTexture(bgMask)

local centerDot = frame:CreateTexture(nil, "ARTWORK")
centerDot:SetTexture(Config.CENTER_ICON)
centerDot:SetSize(24, 24)
centerDot:SetPoint("CENTER", frame, "CENTER", 0, 0)
local dotMask = frame:CreateMaskTexture()
dotMask:SetTexture(Config.CIRCLE_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
dotMask:SetAllPoints(centerDot)
centerDot:AddMaskTexture(dotMask)

local line = frame:CreateLine(nil, "ARTWORK")
line:SetColorTexture(0.2, 0.8, 1, 0.8)
line:SetThickness(2)
line:SetStartPoint("CENTER", 0, 0)
line:SetEndPoint("CENTER", Config.RADIUS * math.sin(-math.pi/6), Config.RADIUS * math.cos(-math.pi/6))

for i = 1, 5 do
    local symFrame = CreateFrame("Frame", nil, frame)
    symFrame:SetSize(Config.SYMBOL_SIZE, Config.SYMBOL_SIZE)
    symFrame:Hide()

    local symBg = symFrame:CreateTexture(nil, "BACKGROUND")
    symBg:SetColorTexture(0, 0, 0, 0.8)
    symBg:SetAllPoints(symFrame)
    
    local tex = symFrame:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints(symFrame)
    
    local symMask = symFrame:CreateMaskTexture()
    symMask:SetTexture(Config.CIRCLE_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    symMask:SetAllPoints(symFrame)
    symBg:AddMaskTexture(symMask)
    tex:AddMaskTexture(symMask)

    symbolTextures[i] = { frame = symFrame, texture = tex }
end

-- ==========================================
-- SYMBOL BROADCAST BAR
-- ==========================================
local buttonBar = CreateFrame("Frame", nil, frame)
buttonBar:SetSize(160, 32)
buttonBar:SetPoint("TOP", frame, "BOTTOM", 0, -10) -- Anchors right under the main circle

-- Give it the same dark semi-transparent background as the tracker
local barBg = buttonBar:CreateTexture(nil, "BACKGROUND")
barBg:SetColorTexture(0.05, 0.05, 0.05, 0.7)
barBg:SetAllPoints(buttonBar)

for i = 1, 5 do
    -- 1. Give the button a unique GLOBAL name (Crucial for secure templates!)
    local btn = CreateFrame("Button", "LuraBroadcastBtn" .. i, buttonBar, "SecureActionButtonTemplate")
    btn:SetSize(24, 24)
    btn:SetPoint("CENTER", buttonBar, "CENTER", (i - 3) * 30, 0)
    
    local tex = btn:CreateTexture(nil, "ARTWORK")
    tex:SetTexture(Config.ICON_PATHS[i])
    tex:SetAllPoints(btn)
    
    local highlight = btn:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetColorTexture(1, 1, 1, 0.2)
    highlight:SetAllPoints(btn)

    btn:RegisterForClicks("AnyUp", "AnyDown")
    btn:SetAttribute("type1", "macro")
    btn:SetAttribute("macrotext1",
        '/run local c=IsInRaid() and "RAID" or (IsInGroup() and "PARTY" or nil); if c then SendChatMessage("SYNC:' .. i .. '", c) end')

    btn:SetScript("PostClick", function(self, button, down)
        if down then return end
        Lura.Tracker:AddSymbol(i)
    end)
    
    -- Tooltips (Standard scripts are safe here)
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Broadcast Symbol", 1, 0.8, 0)
        GameTooltip:AddLine(Config.DEFAULT_PHRASES[i], 1, 1, 1)
        GameTooltip:Show()
    end)
    
    btn:SetScript("OnLeave", function() 
        GameTooltip:Hide() 
    end)
end

-- ==========================================
-- CLEAR BUTTON (Top Left)
-- ==========================================
-- Give this a global name too
local clearBtn = CreateFrame("Button", "LuraClearBtn", frame, "SecureActionButtonTemplate")
clearBtn:SetSize(24, 24)
clearBtn:SetPoint("TOPLEFT", frame, "TOPLEFT", -30, 10)

local clearBtnBg = clearBtn:CreateTexture(nil, "BACKGROUND")
clearBtnBg:SetColorTexture(0.05, 0.05, 0.05, 0.7)
clearBtnBg:SetAllPoints(clearBtn)

local clearBtnText = clearBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
clearBtnText:SetPoint("CENTER", clearBtn, "CENTER", 0, 0)
clearBtnText:SetText("|cFFFF0000X|r") 

local clearBtnLabel = clearBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
clearBtnLabel:SetPoint("LEFT", clearBtn, "RIGHT", 5, 0)
clearBtnLabel:SetText("Clear")

local clearBtnHighlight = clearBtn:CreateTexture(nil, "HIGHLIGHT")
clearBtnHighlight:SetColorTexture(1, 1, 1, 0.2)
clearBtnHighlight:SetAllPoints(clearBtn)

clearBtn:RegisterForClicks("AnyUp", "AnyDown")
clearBtn:SetAttribute("type1", "macro")
clearBtn:SetAttribute("macrotext1",
    '/run local c=IsInRaid() and "RAID" or (IsInGroup() and "PARTY" or nil); if c then SendChatMessage("SYNC:' .. Config.RESET_MESSAGE .. '", c) end')

clearBtn:SetScript("PostClick", function(self, button, down)
    if down then return end
    Lura.Tracker:Clear()
end)

-- ==========================================
-- EXPOSED METHODS
-- ==========================================
function Lura.Tracker:UpdateScaleAndPosition(newScale)
    if not LuraMatchmakerDB then return end
    LuraMatchmakerDB.scale = newScale
    frame:SetScale(newScale)
    
    if LuraMatchmakerDB.posX and LuraMatchmakerDB.posY then
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", LuraMatchmakerDB.posX / newScale, LuraMatchmakerDB.posY / newScale)
    else
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
end

function Lura.Tracker:Toggle()
    if frame:IsShown() then frame:Hide() else frame:Show() end
end

function Lura.Tracker:Clear()
    for i = 1, 5 do symbolTextures[i].frame:Hide() end
    currentSlot = 1
end

function Lura.Tracker:AddSymbol(iconIndex)
    if currentSlot <= 5 then
        if not frame:IsShown() then frame:Show() end 
        symbolTextures[currentSlot].texture:SetTexture(Config.ICON_PATHS[iconIndex])
        symbolTextures[currentSlot].frame:Show()
        currentSlot = currentSlot + 1
    end
end

function Lura.Tracker:UpdateModeUI()
    if not LuraMatchmakerDB then return end
    
    if LuraMatchmakerDB.isSenderMode then
        buttonBar:Show()
        clearBtn:Show()
    else
        buttonBar:Hide()
        clearBtn:Hide()
    end
end

function Lura.Tracker:ApplyLayout()
    if not LuraMatchmakerDB then return end
    local layout = LuraMatchmakerDB.layout or "Circular"

    if layout == "Circular" then
        -- Circular Setup
        frame:SetSize(Config.RADIUS * 2, Config.RADIUS * 2)
        bg:AddMaskTexture(bgMask)
        centerDot:Show()
        line:Show()
        
        -- Position symbols in a circle
        for i = 1, 5 do
            symbolTextures[i].frame:ClearAllPoints()
            symbolTextures[i].frame:SetPoint("CENTER", frame, "CENTER", Config.POSITIONS[i].x, Config.POSITIONS[i].y)
        end
        
        -- Anchor Clear Button to top left
        clearBtn:ClearAllPoints()
        clearBtn:SetPoint("TOPLEFT", frame, "TOPLEFT", -30, 10)
        
    else
        -- Horizontal Bar Setup
        local symSize = Config.SYMBOL_SIZE
        local padX, padY = 10, 10
        local space = 5
        
        local totalW = (symSize * 5) + (space * 4) + (padX * 2)
        local totalH = symSize + (padY * 2)
        
        frame:SetSize(totalW, totalH)
        bg:RemoveMaskTexture(bgMask) -- Reverts to a standard rectangle
        centerDot:Hide()
        line:Hide()
        
        -- Position symbols linearly
        for i = 1, 5 do
            symbolTextures[i].frame:ClearAllPoints()
            local offsetX = padX + ((i - 1) * (symSize + space)) - (totalW / 2) + (symSize / 2)
            symbolTextures[i].frame:SetPoint("CENTER", frame, "CENTER", offsetX, 0)
        end
        
        -- Anchor Clear Button to the right side of the bar
        clearBtn:ClearAllPoints()
        clearBtn:SetPoint("LEFT", frame, "RIGHT", 10, 0)
    end
end