-- region A faire / manquand
--[[
Gen Nuke
Gen emergencyGenerator
Affichage bat

]]
--endregion

local system = require("system")



----------------------------
-- Définition des appareil
----------------------------
--region Battery
local bathighhash = hash("StructureBatteryLarge")
local batlowhash = hash("StructureBattery")
local lCDhash = hash("ModularDeviceLEDdisplay3")
--endregion
--region génération

local ps = {
    panelHash = hash("StructureSolarPanel"),
    dualPanelHash = hash("StructureSolarPanelDual"),
    panel1X5Hash = hash("StructureSolarPanel1x5Single"),
    dualPanel1X5Hash = hash("StructureSolarPanel1x5"),
    panelHeavyHash = hash("StructureSolarPanelReinforced"),
    dualPanelHeavyHash = hash("StructureSolarPanelDualReinforced"),
    panelHeavy1X5Hash = hash("StructureSolarPanel1x5ReinforcedSingle"),
    dualPanelHeavy1X5Hash = hash("StructureSolarPanel1x5Reinforced"),
}
local currentsp = ps.dualPanel1X5Hash
local cabanalsolarpannel = ic.find("")
local emergencyGenerator = hash""
local nuclearGenerator = hash""
local lCDSolarGen = hash("Display Puissance generated solar panel")
local lCDNukeGen = hash("Display Puissance generated nuclear reactor")
local lCDEmergencyGeneratorGen = hash("Display Puissance generated emergency reactor")

--endregion 
--region dijoncteur amont
local dijoncteursolaire = ""
local dijoncteurgenerator = ""
local dijoncteurnuke = ""
local lcdStateBreakerAmontSolarPanel = hash("Display State Breaker Amont Solar Panel")
local lcdStateBreakerAmontgeneratedemergencyreactor = hash("Display State Breaker Amont generated emergency reactor")
local lcdStateBreakerAmontnuclearreactor = hash("Display State Breaker Amont nuclear reactor")
local lcdChargeBreakerAmontSolarPanel = hash("Display Charge Breaker Amont Solar Panel")
local lcdChargeBreakerAmontgeneratedemergencyreactor = hash("Display Charge Breaker Amont generated emergency reactor")
local lcdChargeBreakerAmontnuclearreactor = hash("Display Charge Breaker Amont nuclear reactor")
--endregion
--region bouton amont
local ButtonOpenBreakerSolarPanel =  hash("ModularDeviceRoundButton")
local ButtonCloseBreakerSolarPanel = hash("ModularDeviceFlipCoverButton")
local ButtonOpenBreakerEmergencyGenerator =  hash("ModularDeviceRoundButton")
local ButtonCloseBreakerEmergencyGenerator = hash("ModularDeviceFlipCoverButton")
local ButtonOpenBreakerNuclearReactor =  hash("ModularDeviceRoundButton")
local ButtonCloseBreakerNuclearReactor = hash("ModularDeviceFlipCoverButton")
local MeterPowerGeneratedSolarPanel =  hash("ModularDeviceMeter3x3")
local MeterPowerGeneratedEmergencygenerator =  hash("ModularDeviceMeter3x3")
local MeterPowerGeneratedNuclearreactor =  hash("ModularDeviceMeter3x3")
--endregion

----------------------------
-- Définition des Données
----------------------------
local ratioBat = 0 -- Ratio Battery
local powerReq = 0 --Power Required
local powerAvalable = 0 --Power Avalable
local powerAv = 0 --Power Avarage
local powerAvalableSolar = 0
local ratioBatlow = 0
local ratioBathight = 0
local powerRatioSolar = 0

--init
ic.batch_write(lCDSolarGen,system.enums.LT.Mode,2)

while true do
    yield()
    -- region batterie

        local rawratioBathigt = ic.batch_read(bathighhash,system.enums.LT.Ratio,system.enums.LBM.Average)
        if type(rawratioBathigt) == "number" then
            ratioBathight = rawratioBathigt
        end
        local rawratioBatlow = ic.batch_read(batlowhash,system.enums.LT.Ratio,system.enums.LBM.Average)
        if type(rawratioBatlow) == "number" then
            ratioBatlow = rawratioBatlow
        end
        local ratioBat = (ratioBathight*ratioBatlow)*100

    -- endregion 
    -- region solaire

        local rawPowAvalSp = ic.batch_read(currentsp,system.enums.LT.Charge,system.enums.LBM.Sum)
        if type(rawPowAvalSp) == "number" then
            powerAvalableSolar = rawPowAvalSp
        end
        local rawratioSp = ic.batch_read(currentsp,system.enums.LT.Ratio,system.enums.LBM.Average)
        if type(rawratioSp) == "number" then
            powerRatioSolar = rawratioSp*100
        end
        --region couleur lcd
        if powerRatioSolar >= 75 then
            ic.batch_write(lCDSolarGen,system.enums.LT.Color,1)
        elseif powerRatioSolar >= 50 then
            ic.batch_write(lCDSolarGen,system.enums.LT.Color,5)
        elseif powerRatioSolar >= 25 then
            ic.batch_write(lCDSolarGen,system.enums.LT.Color,3)
        else
            ic.batch_write(lCDSolarGen,system.enums.LT.Color,4)
        end
        -- endregion
        --affichage amont
        ic.batch_write(lCDSolarGen,system.enums.LT.Setting,powerAvalableSolar)

    -- endregion
    
end
