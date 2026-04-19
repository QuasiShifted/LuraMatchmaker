local addonName, Lura = ...

function Lura:InitDB()
    LuraMatchmakerDB = LuraMatchmakerDB or {}
    
    local db = LuraMatchmakerDB
    -- Defaults
    if type(db.layout) ~= "string" then db.layout = "Circular" end
    if type(db.isSenderMode) ~= "boolean" then db.isSenderMode = false end
    if type(db.isDebugMode) ~= "boolean" then db.isDebugMode = false end
    if type(db.minimapAngle) ~= "number" then db.minimapAngle = math.rad(225) end
    if type(db.scale) ~= "number" then db.scale = 1.0 end
end

-- Slash Commands
SLASH_LURAMATCHMAKER1 = "/luramm"
SlashCmdList["LURAMATCHMAKER"] = function(msg)
    local command = string.lower(msg)
    if command == "reset" then
        LuraMatchmakerDB.minimapAngle = math.rad(225)
        Lura.Minimap:UpdatePosition()
        
        LuraMatchmakerDB.posX = nil
        LuraMatchmakerDB.posY = nil
        Lura.Tracker:UpdateScaleAndPosition(LuraMatchmakerDB.scale or 1.0)
    elseif command == "ui" then
        Lura.Tracker:Toggle()
    else
        Lura.Settings:Toggle()
    end
end