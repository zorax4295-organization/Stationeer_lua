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
        open = ic.find("Button Open Breaker Solar Panel"),
        close = ic.find("Button Close Breaker Solar Panel"),
    },
    emergcyGenerator = {
        open = ic.find("Button Open Breaker Emergency Generator"),
        close = ic.find("Button Close Breaker Emergency Generator"),
    },
    nuclearReactor = {
        open = ic.find("Button Open Breaker Nuclear Reactor"),
        close = ic.find("Button Close Breaker Nuclear Reactor"),
    },
}
local solarPanelHash = {
    panel = hash("StructureSolarPanel"),
    dualPanel = hash("StructureSolarPanelDual"),
    panel1X5 = hash("StructureSolarPanel1x5Single"),
    dualPanel1X5 = hash("StructureSolarPanel1x5"),
    panelHeavy = hash("StructureSolarPanelReinforced"),
    dualPanelHeavy = hash("StructureSolarPanelDualReinforced"),
    panelHeavy1X5 = hash("StructureSolarPanel1x5ReinforcedSingle"),
    dualPanelHeavy1X5 = hash("StructureSolarPanel1x5Reinforced"),
}
--#endregion
--#region Sortie

local meter = {
    PGenerated = {
        solarPanelId = ic.find("Meter Power Generated Solar Panel"),
        emergcyGenerator = ic.find("Meter Power Generated Emergency generator"),
        nuclearReactor = ic.find("Meter Power Generated Nuclear Reactor"),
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
        charge = ic.find("Display Battery Charge"),
        energy = ic.find("Display Battery Energy"),
        autonomie = ic.find("Display Battery Autonomie"),
    },
    network_A = {
        breaker = {
            state = ic.find("Display State Breaker Aval Net A"),
            charge = ic.find("Display Charge Breaker Aval Net A"),
        },
    },
    network_B = {
        breaker = {
            state = ic.find("Display State Breaker Aval Net B"),
            charge = ic.find("Display Charge Breaker Aval Net B"),
        },
    },
    network_C = {
        breaker = {
            state = ic.find("Display State Breaker Aval Net C"),
            charge = ic.find("Display Charge Breaker Aval Net C"),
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
        --#region Lecture ratioTotal solarPanel
        local rowMaxPower = ic.batch_read(hash, LT.Maximum, LBM.Sum)
        maxPower = maxPower + rowMaxPower
        --#endregion
    end

    --#region Empeche la division par 0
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



----------------------------
-- Init du système
----------------------------
--#region

system.safe.writeId(display.solarPanel.puissanceId, LT.Mode, system.utils.displayMode("Power"))
--#endregion



while true do
    updatePuissanceSolarPanel()

    yield()
end