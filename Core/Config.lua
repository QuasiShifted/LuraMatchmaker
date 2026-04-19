local addonName, Lura = ...
Lura.Config = {}

local Config = Lura.Config

Config.RADIUS = 70
Config.SYMBOL_SIZE = 28
Config.RESET_MESSAGE = "Lura:Clear"
Config.CIRCLE_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"

-- Custom Icon Paths (Change these strings to match your actual file names!)
Config.MINIMAP_ICON = "Interface\\AddOns\\LuraMatchmaker\\Textures\\minimap_icon.blp"
Config.CENTER_ICON = "Interface\\AddOns\\LuraMatchmaker\\Textures\\center_icon.blp"

-- Default phrases if the user's DB is empty
Config.DEFAULT_PHRASES = {
    "Lura:T",
    "Lura:Triangle",
    "Lura:Circle",
    "Lura:X",
    "Lura:Diamond"
}

-- Matching WoW Raid Icons (1=Star, 4=Triangle, 2=Circle, 7=Cross, 3=Diamond)
Config.ICON_PATHS = {
    "Interface\\AddOns\\LuraMatchmaker\\Textures\\rune_t.tga",        -- Slot 1: T
    "Interface\\AddOns\\LuraMatchmaker\\Textures\\rune_triangle.tga", -- Slot 2: Triangle
    "Interface\\AddOns\\LuraMatchmaker\\Textures\\rune_circle.tga",   -- Slot 3: Circle
    "Interface\\AddOns\\LuraMatchmaker\\Textures\\rune_cross.tga",    -- Slot 4: Cross
    "Interface\\AddOns\\LuraMatchmaker\\Textures\\rune_diamond.tga",  -- Slot 5: Diamond
}

Config.POSITIONS = {
    {x = 0, y = Config.RADIUS},
    {x = Config.RADIUS * math.sin(math.pi/3),   y = Config.RADIUS * math.cos(math.pi/3)},
    {x = Config.RADIUS * math.sin(2*math.pi/3), y = Config.RADIUS * math.cos(2*math.pi/3)},
    {x = 0, y = -Config.RADIUS},
    {x = Config.RADIUS * math.sin(4*math.pi/3), y = Config.RADIUS * math.cos(4*math.pi/3)}
}