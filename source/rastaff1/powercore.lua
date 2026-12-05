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
local emergencyGenerator = hash""
local nuclearGenerator = hash""
local lCDSolarGen = hash("Display Puissance generated solar panel")
local lCDNukeGen = hash("Display Puissance generated nuclear reactor")
local lCDEmergencyGeneratorGen = hash("Display Puissance generated emergency reactor")

--endregion 
--region dijoncteur amont
local dijoncteur = hash("CircuitBreakerHeavy")
local dijoncteursolaire = ic.find("Heavy Breaker Solar panel")
local dijoncteurgenerator = hash("")
local dijoncteurnuke = hash("")
local lcdStateBreakerAmontSolarPanel = hash("Display State Breaker Amont Solar Panel")
local lcdStateBreakerAmontgeneratedemergencyreactor = hash("Display State Breaker Amont generated emergency reactor")
local lcdStateBreakerAmontnuclearreactor = hash("Display State Breaker Amont nuclear reactor")
local lcdChargeBreakerAmontSolarPanel = hash("Display Charge Breaker Amont Solar Panel")
local lcdChargeBreakerAmontgeneratedemergencyreactor = hash("Display Charge Breaker Amont generated emergency reactor")
local lcdChargeBreakerAmontnuclearreactor = hash("Display Charge Breaker Amont nuclear reactor")
--endregion
--region bouton amont
local ButtonOpenBreakerSolarPanel =  ic.find("Button Open Breaker Solar Panel")
local ButtonCloseBreakerSolarPanel = ic.find("Button Close Breaker Solar Panel")
local ButtonOpenBreakerEmergencyGenerator =  ic.find("Button Open Breaker Emergency Generator")
local ButtonCloseBreakerEmergencyGenerator = ic.find("Button Close Breaker Emergency Generator")
local ButtonOpenBreakerNuclearReactor =  ic.find("Button Open Breaker Nuclear Reactor")
local ButtonCloseBreakerNuclearReactor = ic.find("Button Close Breaker Nuclear Reactor")
local MeterPowerGeneratedSolarPanel =  ic.find("Meter Power Generated Solar Panel")
local MeterPowerGeneratedEmergencygenerator =ic.find("Meter Power Generated Emergency generator")
local MeterPowerGeneratedNuclearreactor = ic.find("Meter Power Generated Nuclear reactor")
local meter3x3 = hash("ModularDeviceMeter3x3")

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
local statebreaksolar = 0
local powermaxsolarbreak = 0
local poweractualsolarbreak = 0
local powerRatioSolarbreak=0

--init

ic.batch_write_name(lCDhash,lCDSolarGen,system.enums.LT.Mode,2)
ic.batch_write_name(lCDhash,lCDEmergencyGeneratorGen,system.enums.LT.Mode,2)
ic.batch_write_name(lCDhash,lCDNukeGen,system.enums.LT.Mode,2)
ic.batch_write_name(lCDhash,lcdStateBreakerAmontSolarPanel,system.enums.LT.Mode,10)
ic.batch_write_name(lCDhash,lcdChargeBreakerAmontSolarPanel,system.enums.LT.Mode,1)
system.safe.writeId(ButtonOpenBreakerSolarPanel,system.enums.LT.Color,4)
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
        print(powerRatioSolar)
        yield()
        --region couleur lcd
        if powerRatioSolar >= 75 then
            ic.batch_write_name(lCDhash,lCDSolarGen,system.enums.LT.Color,2)
        elseif powerRatioSolar >= 50 and powerRatioSolar < 75 then
            ic.batch_write_name(lCDhash,lCDSolarGen,system.enums.LT.Color,5)
        elseif powerRatioSolar >= 25 and powerRatioSolar < 50 then
            ic.batch_write_name(lCDhash,lCDSolarGen,system.enums.LT.Color,3)
        else
            ic.batch_write_name(lCDhash,lCDSolarGen,system.enums.LT.Color,4)
        end
        -- endregion
        --affichage amont
        ic.batch_write_name(meter3x3,MeterPowerGeneratedSolarPanel,system.enums.LT.Setting,powerRatioSolar)
        ic.batch_write_name(lCDhash,lCDSolarGen,system.enums.LT.Setting,powerAvalableSolar)
        --region dijoncteur
        statebreaksolar = system.safe.readId(dijoncteursolaire,system.enums.LT.Mode)
        --#region lcd state
        if statebreaksolar == 1 then
            ic.batch_write_name(lCDhash,lcdStateBreakerAmontSolarPanel,system.enums.LT.On,0)
            ic.batch_write_name(lCDhash,lcdStateBreakerAmontSolarPanel,system.enums.LT.Setting,pack_ascii6("Tripped"))
            yield()
            ic.batch_write_name(lCDhash,lcdStateBreakerAmontSolarPanel,system.enums.LT.On,1)
        elseif statebreaksolar == 2  then
            ic.batch_write_name(lCDhash,lcdStateBreakerAmontSolarPanel,system.enums.LT.Setting,pack_ascii6("Closed"))
        else
            ic.batch_write_name(lCDhash,lcdStateBreakerAmontSolarPanel,system.enums.LT.Setting,pack_ascii6("Open"))
        end
        --endregion

        powermaxsolarbreak = system.safe.readId(dijoncteursolaire,system.enums.LT.Setting)
        poweractualsolarbreak = system.safe.readId(dijoncteursolaire,system.enums.LT.PowerActual)
        
        powerRatioSolarbreak = ( poweractualsolarbreak / powermaxsolarbreak) 
        
        ic.batch_write_name(lCDhash,lcdChargeBreakerAmontSolarPanel,system.enums.LT.Setting,powerRatioSolarbreak)
        
        if system.safe.readId(ButtonCloseBreakerSolarPanel,system.enums.LT.Activate) == 1 then
            system.safe.writeId(dijoncteursolaire,system.enums.LT.On,1)
        elseif system.safe.readId(ButtonOpenBreakerSolarPanel,system.enums.LT.Activate) == 1 then
            system.safe.writeId(ButtonOpenBreakerSolarPanel,system.enums.LT.Open,0)
            system.safe.writeId(dijoncteursolaire,system.enums.LT.On,0)
        end

        --endregion
    -- endregion
    
end
