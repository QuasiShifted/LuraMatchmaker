local addonName, Lura = ...
Lura.Events = CreateFrame("Frame", "LuraEventsFrame")
local events = Lura.Events

function events:UpdateChatRegistrations()
    Lura.Events:RegisterEvent("CHAT_MSG_PARTY")
    Lura.Events:RegisterEvent("CHAT_MSG_PARTY_LEADER")
    Lura.Events:RegisterEvent("CHAT_MSG_RAID")
    Lura.Events:RegisterEvent("CHAT_MSG_RAID_LEADER")
end

events:RegisterEvent("ADDON_LOADED")

events:SetScript("OnEvent", function(self, event, ...)
    if event == "CHAT_MSG_PARTY" or event == "CHAT_MSG_PARTY_LEADER" or event == "CHAT_MSG_RAID" or event == "CHAT_MSG_RAID_LEADER" then
        local message, sender, _, _, _, _, _, _, _, _, _, guid = ...

        if LuraMatchmakerDB and LuraMatchmakerDB.isDebugMode == true then
            print("|cFF00FF00[Lura]|r event=" .. tostring(event))
            print("|cFF00FF00[Lura]|r message=" .. tostring(message) .. " sender=" .. tostring(sender))
            print("|cFF00FF00[Lura]|r guid=" .. tostring(guid) .. " playerGUID=" .. tostring(UnitGUID("player")))
            print("|cFF00FF00[Lura]|r guidMatch=" .. tostring(guid == UnitGUID("player")))
        end

        -- Block self-echoes via GUID (reliable across all realm/name formats)
        if guid == UnitGUID("player") then
            if LuraMatchmakerDB and LuraMatchmakerDB.isDebugMode == true then
                print("|cFFFF0000[Lura]|r blocked by GUID filter")
            end
            return
        end

        -- Get the phrase we are supposed to be looking for
        local syncClearTrigger = "SYNC:" .. Lura.Config.RESET_MESSAGE
        -- If the hidden message matches our clear phrase, wipe the UI
        if message == syncClearTrigger then
            Lura.Tracker:Clear()
        elseif message:find("SYNC:") then
            if LuraMatchmakerDB.isDebugMode == true then
                print(message:sub(6))
                print(message)
            end
            local index = tonumber(message:sub(6))
            if index then Lura.Tracker:AddSymbol(index) end
        end
        return
    end
    
    if event == "ADDON_LOADED" then
        local loadedAddon = ...
        if loadedAddon == addonName then
            Lura:InitDB()
            
            Lura.Tracker:ApplyLayout()
            Lura.Tracker:UpdateScaleAndPosition(LuraMatchmakerDB.scale)
            Lura.Tracker:UpdateModeUI() -- ADD THIS LINE
            self:UpdateChatRegistrations()
        end
        return
    end
end)