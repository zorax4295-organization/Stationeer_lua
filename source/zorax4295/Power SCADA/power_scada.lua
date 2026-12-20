----------------------------
-- import de la librairie
----------------------------

local system = require("system")


----------------------------
-- Définition des appareil
----------------------------

--#region Entrée

local button = {
    solarPanel = {
        openId = ic.find("Button Open Breaker Solar Panel"),
        closeId = ic.find("Button Close Breaker Solar Panel"),
    },
    emergcyGenerator = {
        openId = ic.find("Button Open Breaker Emergency Generator"),
        closeId = ic.find("Button Close Breaker Emergency Generator"),
    },
    nuclearReactor = {
        openId = ic.find("Button Open Breaker Nuclear Reactor"),
        closeId = ic.find("Button Close Breaker Nuclear Reactor"),
    },
}
local solarPanelHash = {
    panelHash = hash("StructureSolarPanel"),
    dualPanelHash = hash("StructureSolarPanelDual"),
    panel1X5Hash = hash("StructureSolarPanel1x5Single"),
    dualPanel1X5Hash = hash("StructureSolarPanel1x5"),
    panelHeavyHash = hash("StructureSolarPanelReinforced"),
    dualPanelHeavyHash = hash("StructureSolarPanelDualReinforced"),
    panelHeavy1X5Hash = hash("StructureSolarPanel1x5ReinforcedSingle"),
    dualPanelHeavy1X5Hash = hash("StructureSolarPanel1x5Reinforced"),
}
local breaker = {
    heavy = {
        solarPanelId = ic.find("Heavy Circuit Breaker solar panel"),
        nuclearReactorId = ic.find("Heavy Circuit Breaker nuclear reactor"),
        emergcyGeneratorId = ic.find("Heavy Circuit Breaker emergency generator"),
        network_AId = ic.find("Heavy Circuit Breaker net A"),
        network_BId = ic.find("Heavy Circuit Breaker net B"),
        network_CId = ic.find("Heavy Circuit Breaker net C"),
    }
}
--#endregion
--#region Sortie

local meter = {
    PGenerated = {
        solarPanelId = ic.find("Meter Power Generated Solar Panel"),
        emergcyGeneratorId = ic.find("Meter Power Generated Emergency generator"),
        nuclearReactorId = ic.find("Meter Power Generated Nuclear Reactor"),
    }
}
local display = {
    solarPanel = {
        breaker = {
            stateId = ic.find("Display State Breaker Amont Solar Panel"),
            chargeId = ic.find("Display Charge Breaker Amont Solar Panel"),
        },
        puissanceId = ic.find("Display Puissance Generated Solar Panel"),
    },
    emergcyGenerator = {
        breaker = {
            stateId = ic.find("Display State Breaker Amont Emergency Generator"),
            chargeId = ic.find("Display Charge Breaker Amont Emergency Generator"),
        },
        puissanceId = ic.find("Display Puissance Generated Emergency Generator"),
    },
    nuclearReactor = {
        breaker = {
            stateId = ic.find("Display State Breaker Amont Nuclear Reactor"),
            chargeId = ic.find("Display Charge Breaker Amont Nuclear Reactor"),
        },
        puissanceId = ic.find("Display Puissance Generated Nuclear Reactor"),
    },
    mainBattery = {
        chargeId = ic.find("Display Battery Ratio"),
        energyId = ic.find("Display Battery Energy"),
        autonomieId = ic.find("Display Battery Autonomie"),
    },
    network_A = {
        breaker = {
            stateId = ic.find("Display State Breaker Aval Net A"),
            chargeId = ic.find("Display Charge Breaker Aval Net A"),
        },
    },
    network_B = {
        breaker = {
            stateId = ic.find("Display State Breaker Aval Net B"),
            chargeId = ic.find("Display Charge Breaker Aval Net B"),
        },
    },
    network_C = {
        breaker = {
            stateId = ic.find("Display State Breaker Aval Net C"),
            chargeId = ic.find("Display Charge Breaker Aval Net C"),
        },
    },
}
--#endregion


----------------------------
-- Définition des donnés
----------------------------
--#region données

local LT = ic.enums.LogicType
local LBM = ic.enums.LogicBatchMethod
local PGeneratedSolarPanel = 0
local ratioSolarPanel = 0
--#endregion


----------------------------
-- Définition des functions
----------------------------

local function updatePuissanceSolarPanel()
    PGeneratedSolarPanel = 0
    local maxPower = 0
    for _, hash in pairs(solarPanelHash) do
        --#region Lecture de la puissance générer
        local rowPGenerated = ic.batch_read(hash, LT.Charge, LBM.Sum)
        if not system.utils.isNaN(rowPGenerated) then
            PGeneratedSolarPanel = PGeneratedSolarPanel + rowPGenerated
        end
        --#endregion
        --#region Lecture Puissance Max solarPanel
        local rowMaxPower = ic.batch_read(hash, LT.Maximum, LBM.Sum)
        maxPower = maxPower + rowMaxPower
        --#endregion
    end

    --#region Empeche la division par 0 et calcule du ratio total des panneau solair
    if maxPower > 0 then
        ratioSolarPanel = PGeneratedSolarPanel / maxPower
    else
        ratioSolarPanel = 0
    end
    --#endregion
    --#region Définition de la couleur du display des panneau solair
    if ratioSolarPanel >= 0.75 then
        system.safe.writeId(display.solarPanel.puissanceId, LT.Color, 2, "Display Puissance Generated Solar Panel")
    elseif ratioSolarPanel >= 0.50 then
        system.safe.writeId(display.solarPanel.puissanceId, LT.Color, 5, "Display Puissance Generated Solar Panel")
    elseif ratioSolarPanel >= 0.25 then
        system.safe.writeId(display.solarPanel.puissanceId, LT.Color, 3, "Display Puissance Generated Solar Panel")
    else
        system.safe.writeId(display.solarPanel.puissanceId, LT.Color, 4, "Display Puissance Generated Solar Panel")
    end
    --#endregion
    system.safe.writeId(display.solarPanel.puissanceId, LT.Setting, PGeneratedSolarPanel, "Display Puissance Generated Solar Panel")
    system.safe.writeId(meter.PGenerated.solarPanelId, LT.Setting, ratioSolarPanel, "Meter Power Generated Solar Panel")
end
local function updateBreakerSolarPanel()
    --#region Actualisation du state
    local breakerState = system.safe.readId(breaker.heavy.solarPanelId, LT.Mode, "Heavy Circuit Breaker solar panel")
    if breakerState == 0 then
        system.safe.writeId(display.solarPanel.breaker.stateId, LT.Setting, pack_ascii6("Ouvert"), "Display State Breaker Amont Solar Panel")
    elseif breakerState == 1 then
        system.safe.writeId(display.solarPanel.breaker.stateId, LT.Setting, pack_ascii6("Tripped"), "Display State Breaker Amont Solar Panel")
    else
        system.safe.writeId(display.solarPanel.breaker.stateId, LT.Setting, pack_ascii6("Fermé"), "Display State Breaker Amont Solar Panel")
    end
    --#endregion

    --#region Actualisation de la charge

    local breakerPowerActual = system.safe.readId(breaker.heavy.solarPanelId, LT.PowerActual, "Heavy Circuit Breaker solar panel")
    local breakerSetting = system.safe.readId(breaker.heavy.solarPanelId, LT.Setting, "Heavy Circuit Breaker solar panel")
    local ratioCharge = 0
    if breakerSetting > 0 then
        ratioCharge = breakerPowerActual / breakerSetting
    else
        ratioCharge = 0
    end
    system.safe.writeId(display.solarPanel.breaker.chargeId, LT.Setting, ratioCharge, "Display Charge Breaker Amont Solar Panel")
    --#endregion
end



----------------------------
-- Init du système
----------------------------
--#region

system.safe.writeId(display.solarPanel.puissanceId, LT.Mode, system.utils.displayMode("Power"))
system.safe.writeId(display.solarPanel.breaker.stateId, LT.Mode, system.utils.displayMode("String"), "Display State Breaker Amont Solar Panel")
system.safe.writeId(display.solarPanel.breaker.chargeId, LT.Mode, system.utils.displayMode("Power"), "Display Charge Breaker Amont Solar Panel")
--#endregion



while true do
    updatePuissanceSolarPanel()
    updateBreakerSolarPanel()

    yield()
end