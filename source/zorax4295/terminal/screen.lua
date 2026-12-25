-----------------------------------------------------
-- import de la librairie
-----------------------------------------------------

local system = require("system")
local scriptedScreen = require("scriptedScreen")

-----------------------------------------------------
-- Création des écran
-----------------------------------------------------

--Id de la page actuellement afficher
local currentUi = "main"

--Liste toute les page 
local ui = {
    main = scriptedScreen.createScreen("main", currentUi)
}
local w , h = scriptedScreen.getScreenSize(ui.main.surface, "StructureConsoleMonitor")

-----------------------------------------------------
-- Initialisation des ecran
-----------------------------------------------------

ui.main.clear()
ui.main.set()

----------------------------
-- Définition des données
----------------------------

local terminalVersion = "0.1"
local userName = "zorax4295"




-----------------------------------------------------
-- Construction des ui
-----------------------------------------------------

local elements = {
    background = ui.main.surface:element({
        id = "background", type = "panel",
        rect = { unit = "px", x = 0, y = 0, w = w, h = h },
        props = { z_index = 0 },
        style = {
            bg = "#111A20",
        },
    }),
    labelTitle = ui.main.surface:element({
        id = "labelTitle", type = "label",
        rect = { unit = "px", x = 5, y = 0, w = 270, h = 42 },
        props = {
            text = "COMMAND LINE INTERFACE - " ..
            system.utils.color("Yellow", "V") ..
            system.utils.color("Pink", terminalVersion),
            z_index = 0
        },
        style = {
            font_size = 16,
            color = "#67C896",
            align = "left",
        },
    }),
    lineTitle = ui.main.surface:element({
        id = "lineTitle", type = "line",
        props = {
            x1 = 10, y1 = 54,
            x2 = 440, y2 = 54,
            z_index = 0,
        },
        style = {
            color = "#34434A", --Arc color
            thickness = 2, --Épaisseur en pixels (2 par défaut)
        },
    }),
    labelConnection = ui.main.surface:element({
        id = "labelConnection", type = "label",
        rect = { unit = "px", x = 275, y = 0, w = 180, h = 42 },
        props = { text = "Connected : " .. system.utils.color("Yellow", userName), z_index = 0 },
        style = {
            font_size = 11,
            color = "#FFFFFF",
            align = "right",
        },
    })
}