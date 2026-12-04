local system = require("system")

----------------------------
-- Définition des appareil
----------------------------
local bathighhash = hash("StructureBatteryLarge")
local batlowhash = hash("StructureBattery")
local lCDhash = hash("ModularDeviceLEDdisplay3")
local lCDSolarGen = "Display Puissance generated solar panel"
local lCDNukeGen = "Display Puissance generated nuclear reactor"
local lCDEmergencyGeneratorGen = "Display Puissance generated emergency reactor"
----------------------------
-- Définition des Données
----------------------------
local LT = ic.enums.LogicType
local ratioBat = 0 -- Ratio Battery
local powerReq = 0 --Power Required
local powerAvalable = 0 --Power Avalable
local powerAv = 0 --Power Avarage

while true do
    ic.batch_write_name(LCDhash,"")
end
