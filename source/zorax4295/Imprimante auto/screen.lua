----------------------------------Explication du programme--------------------------------------
-- Se système est conçus pour s'afficher sur cette écran : ModularDeviceConsole
-- La taille de l'écran est de : w=460px | h=460px
-- L'angle des bordure de l'ecran est de 58°
-- Cette écran à été dimmensionné avec : https://www.figma.com
---------------------------------------Objectif-------------------------------------------------

------------------------------------------------------------------------------------------------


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
local w , h = scriptedScreen.getScreenSize(ui.main.surface, "ModularDeviceConsole")

-- Déffinition de la taille de l'écran virtuelle
print(system.log.time() .. "h " .. system.log.level("debug") .. " : W = " .. w .. " | H = " .. h)


-----------------------------------------------------
-- Initialisation des ecran
-----------------------------------------------------

ui.main.clear()
ui.main.set()

-----------------------------------------------------
-- Déffinition des données
-----------------------------------------------------

local url = {
    stateDone = "",
    stateStop = "",
    stateRun = "",
    stateEmpty = "",
}


-----------------------------------------------------
-- Construction des ui
-----------------------------------------------------

local element = {
    background = ui.main.surface:element({
        id = "background", type = "panel",
        rect = { unit = "px", x = 0, y = 0, w = w, h = h },
        props = { z_index = 0 },
        style = {
            bg = "#FFFFFF",
        },
    }),
}