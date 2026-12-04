local system = require("system")

----------------------------
-- Définition des appareil
----------------------------
local bathighhash = hash("StructureBatteryLarge")
local batlowhash = hash("StructureBattery")
local lCDhash = hash("ModularDeviceLEDdisplay3")
--génération
local PS = {
    panelHash = hash("StructureSolarPanel"),
    dualPanelHash = hash("StructureSolarPanelDual"),
    panel1X5Hash = hash("StructureSolarPanel1x5Single"),
    dualPanel1X5Hash = hash("StructureSolarPanel1x5"),
    panelHeavyHash = hash("StructureSolarPanelReinforced"),
    dualPanelHeavyHash = hash("StructureSolarPanelDualReinforced"),
    panelHeavy1X5Hash = hash("StructureSolarPanel1x5ReinforcedSingle"),
    dualPanelHeavy1X5Hash = hash("StructureSolarPanel1x5Reinforced")
}

local emergencyGenerator = hash""
local nuclearGenerator = hash""
local lCDSolarGen = "Display Puissance generated solar panel"
local lCDNukeGen = "Display Puissance generated nuclear reactor"
local lCDEmergencyGeneratorGen = "Display Puissance generated emergency reactor"
--dijoncteur amont
local dijoncteursolaire = ""
local dijoncteurgenerator = ""
local dijoncteurnuke = ""
local lcdStateBreakerAmontSolarPanel = "Display State Breaker Amont Solar Panel"
local lcdStateBreakerAmontgeneratedemergencyreactor = "Display State Breaker Amont generated emergency reactor"
local lcdStateBreakerAmontnuclearreactor = "Display State Breaker Amont nuclear reactor"
local lcdChargeBreakerAmontSolarPanel = "Display Charge Breaker Amont Solar Panel"
local lcdChargeBreakerAmontgeneratedemergencyreactor = "Display Charge Breaker Amont generated emergency reactor"
local lcdChargeBreakerAmontnuclearreactor = "Display Charge Breaker Amont nuclear reactor"
--bouton amont
local ButtonOpenBreakerSolarPanel =  "ModularDeviceRoundButton"
local ButtonCloseBreakerSolarPanel = "ModularDeviceFlipCoverButton"
local ButtonOpenBreakerEmergencyGenerator =  "ModularDeviceRoundButton"
local ButtonCloseBreakerEmergencyGenerator = "ModularDeviceFlipCoverButton"
local ButtonOpenBreakerNuclearReactor =  "ModularDeviceRoundButton"
local ButtonCloseBreakerNuclearReactor = "ModularDeviceFlipCoverButton"
local MeterPowerGeneratedSolarPanel =  "ModularDeviceMeter3x3"
local MeterPowerGeneratedEmergencygenerator =  "ModularDeviceMeter3x3"
local MeterPowerGeneratedNuclearreactor =  "ModularDeviceMeter3x3"


----------------------------
-- Définition des Données
----------------------------
local ratioBat = 0 -- Ratio Battery
local powerReq = 0 --Power Required
local powerAvalable = 0 --Power Avalable
local powerAv = 0 --Power Avarage

while true do
    --batterie
    local ratioBathigt = ic.batch_read(bathighhash,system.enums.LT.Ratio,system.enums.LBM.Average)
    local ratioBatlow = ic.batch_read(batlowhash,system.enums.LT.Ratio,system.enums.LBM.Average)
    local ratioBat = (ratioBathigt*ratioBatlow)*100
    
    --solaire
    for key, value in pairs(PS) do
        local powerAvalableSolar = ic.batch_read(value,system.enums.LT.Charge,system.enums.LBM.Sum)
    end

end
