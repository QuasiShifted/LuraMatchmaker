local addonName, Lura = ...
Lura.Minimap = {}

local iconLib

local function InitMinimapIcon()
    local LibStub_ = _G["LibStub"]
    if not LibStub_ then return end

    local ldb   = LibStub_("LibDataBroker-1.1", true)
    iconLib     = LibStub_("LibDBIcon-1.0", true)
    if not ldb or not iconLib then return end

    local ldbObject = ldb:NewDataObject(addonName, {
        type  = "launcher",
        text  = "LuraMatchmaker",
        icon  = Lura.Config.MINIMAP_ICON,
        OnClick = function(self, button)
            if button == "LeftButton" then
                Lura.Tracker:Toggle()
            elseif button == "RightButton" then
                Lura.Settings:Toggle()
            end
        end,
        OnTooltipShow = function(tooltip)
            tooltip:SetText("LuraMatchmaker", 1, 1, 1)
            tooltip:AddLine("Left-Click: Toggle Tracker", 1, 0.8, 0)
            tooltip:AddLine("Right-Click: Settings", 1, 0.8, 0)
            tooltip:Show()
        end,
    })

    if not LuraMatchmakerDB.minimap then LuraMatchmakerDB.minimap = {} end
    iconLib:Register(addonName, ldbObject, LuraMatchmakerDB.minimap)
end

do
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("ADDON_LOADED")
    frame:SetScript("OnEvent", function(self, event, arg1)
        if event == "ADDON_LOADED" and arg1 == addonName then
            InitMinimapIcon()
            self:UnregisterEvent("ADDON_LOADED")
        end
    end)
end