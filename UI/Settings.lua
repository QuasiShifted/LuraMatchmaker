local addonName, Lura = ...
Lura.Settings = {}

local settingsFrame = CreateFrame("Frame", "LuraMatchmakerSettings", UIParent, "BasicFrameTemplateWithInset")
settingsFrame:SetSize(380, 180)
settingsFrame:SetPoint("CENTER")
settingsFrame:SetFrameStrata("HIGH")
settingsFrame:Hide()
settingsFrame:SetMovable(true)
settingsFrame:EnableMouse(true)
settingsFrame:RegisterForDrag("LeftButton")
settingsFrame:SetScript("OnDragStart", settingsFrame.StartMoving)
settingsFrame:SetScript("OnDragStop", settingsFrame.StopMovingOrSizing)

settingsFrame.title = settingsFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
settingsFrame.title:SetPoint("CENTER", settingsFrame.TitleBg, "CENTER", 0, 0)
settingsFrame.title:SetText("LuraMatchmaker Settings")

-- Checkboxes
local function CreateCheckbox(parent, label, yOffset, dbKey)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", parent, "TOPLEFT", 15, yOffset)
    cb.text = cb:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    cb.text:SetPoint("LEFT", cb, "RIGHT", 5, 0)
    cb.text:SetText(label)
    cb:SetScript("OnShow", function(self) self:SetChecked(LuraMatchmakerDB[dbKey]) end)
    cb:SetScript("OnClick", function(self)
        LuraMatchmakerDB[dbKey] = self:GetChecked()
        Lura.Events:UpdateChatRegistrations()
    end)
    return cb
end

-- Add the Sender Mode toggle at the top left
local cbMode = CreateCheckbox(settingsFrame, "Enable Sender Mode", -20, "isSenderMode")
-- We overwrite the default OnClick for this specific box so it updates the Tracker UI
cbMode:SetScript("OnClick", function(self)
    LuraMatchmakerDB.isSenderMode = self:GetChecked()
    Lura.Tracker:UpdateModeUI()
end)

-- Add the Debug Mode toggle at the top right
local cbMode = CreateCheckbox(settingsFrame, "Enable Debug Mode", -45, "isDebugMode")
-- We overwrite the default OnClick for this specific box so it updates the Tracker UI
cbMode:SetScript("OnClick", function(self)
    LuraMatchmakerDB.isDebugMode = self:GetChecked()
    Lura.Tracker:UpdateModeUI()
end)

-- Add Layout Dropdown Menu
local layoutLabel = settingsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
layoutLabel:SetPoint("TOPRIGHT", settingsFrame, "TOPRIGHT", -55, -25)
layoutLabel:SetText("Tracker Layout")

local layoutDropdown = CreateFrame("Frame", "LuraMMLayoutDropdown", settingsFrame, "UIDropDownMenuTemplate")
layoutDropdown:SetPoint("TOPRIGHT", settingsFrame, "TOPRIGHT", -10, -40)
UIDropDownMenu_SetWidth(layoutDropdown, 100)

local function OnLayoutClick(self, arg1, arg2, checked)
    LuraMatchmakerDB.layout = arg1
    UIDropDownMenu_SetText(layoutDropdown, arg1)
    Lura.Tracker:ApplyLayout()
end

local function InitializeLayoutDropdown(self, level)
    -- Safely check the DB in case it hasn't loaded yet
    local currentLayout = (LuraMatchmakerDB and LuraMatchmakerDB.layout) or "Circular"

    local info = UIDropDownMenu_CreateInfo()
    info.text = "Circular"
    info.arg1 = "Circular"
    info.func = OnLayoutClick
    info.checked = (currentLayout == "Circular")
    UIDropDownMenu_AddButton(info, level)

    info = UIDropDownMenu_CreateInfo()
    info.text = "Horizontal"
    info.arg1 = "Horizontal"
    info.func = OnLayoutClick
    info.checked = (currentLayout == "Horizontal")
    UIDropDownMenu_AddButton(info, level)
end

UIDropDownMenu_Initialize(layoutDropdown, InitializeLayoutDropdown)

-- Ensure the dropdown text shows the current setting when the frame opens safely
settingsFrame:HookScript("OnShow", function()
    local currentLayout = (LuraMatchmakerDB and LuraMatchmakerDB.layout) or "Circular"
    UIDropDownMenu_SetText(layoutDropdown, currentLayout)
end)

-- Scale Slider
local scaleSlider = CreateFrame("Slider", "LuraMatchmakerScaleSlider", settingsFrame, "OptionsSliderTemplate")
scaleSlider:SetPoint("BOTTOM", settingsFrame, "BOTTOM", 0, 55)
scaleSlider:SetMinMaxValues(0.5, 2.5) 
scaleSlider:SetValueStep(0.1)
scaleSlider:SetObeyStepOnDrag(true)

_G[scaleSlider:GetName() .. "Low"]:SetText("0.5")
_G[scaleSlider:GetName() .. "High"]:SetText("2.5")

scaleSlider:SetScript("OnShow", function(self)
    local val = LuraMatchmakerDB.scale or 1.0
    self:SetValue(val)
    _G[self:GetName() .. "Text"]:SetText(string.format("Tracker Size (%.1fx)", val))
end)

scaleSlider:SetScript("OnValueChanged", function(self, value)
    _G[self:GetName() .. "Text"]:SetText(string.format("Tracker Size (%.1fx)", value))
    if not LuraMatchmakerDB then return end
    if LuraMatchmakerDB.scale == value then return end
    Lura.Tracker:UpdateScaleAndPosition(value)
end)

-- Action Buttons
local testBtn = CreateFrame("Button", nil, settingsFrame, "UIPanelButtonTemplate")
testBtn:SetSize(120, 30)
testBtn:SetPoint("BOTTOM", settingsFrame, "BOTTOM", -65, 15)
testBtn:SetText("Test Symbols")
testBtn:SetScript("OnClick", function()
    Lura.Tracker:Clear()
    for i = 1, 5 do
        Lura.Tracker:AddSymbol(i)
    end
end)

local clearBtn = CreateFrame("Button", nil, settingsFrame, "UIPanelButtonTemplate")
clearBtn:SetSize(120, 30)
clearBtn:SetPoint("BOTTOM", settingsFrame, "BOTTOM", 65, 15)
clearBtn:SetText("Clear Symbols")
clearBtn:SetScript("OnClick", function()
    Lura.Tracker:Clear()
end)

-- Exposed Method
function Lura.Settings:Toggle()
    if settingsFrame:IsShown() then settingsFrame:Hide() else settingsFrame:Show() end
end