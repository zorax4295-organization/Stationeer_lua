--[[
Chaque utilisateur a son propre terminal sur sa tablet
Le programme de la tablet demande si le joeur est acrediter aupres du programme userAuthorization
Pas besoin de mot de passe on recupère directement le pseudo du joueur qui a clicker sur le bouton se connecter

Ensuite le joueur est connecter on a donc recupèrer le level d'acreditation du joueur
Lorsqu'il envoie une commande on transmet au programme maitre le terminal une puce qui n'est pas un écran
- La commande et ses parametre
- Le level d'acreditation
Le programme maitre regarde ensuite si le joueur a un level >= a celui de la commande
Si oui alors elle est executé sinon on renvoie a l'ecran niveau insuffisant
]]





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
local levelList = {
    user = "user",
    moderator = "moderator",
    admin = "admin",
    root = "root",
}
local level = levelList.admin




-----------------------------------------------------
-- Construction des ui
-----------------------------------------------------

--Permet l'imbriquation d'elements dans des container
local container = {
    output = ui.main.surface:element({
        id = "container_main_output", type = "panel",
        rect = { unit = "px", x = 10, y = 69, w = 440, h = 310 },
        style = { bg = "#00000000" }
    }),
    input = ui.main.surface:element({
        id = "container_main_input", type = "panel",
        rect = { unit = "px", x = 10, y = 387, w = 440, h = 65 },
        style = { bg = "#00000000" }
    }),
}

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
        id = "label_title", type = "label",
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
        id = "line_title", type = "line",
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
        id = "label_connection", type = "label",
        rect = { unit = "px", x = 275, y = 0, w = 180, h = 42 },
        props = { text = "Connected : " .. system.utils.color("Yellow", userName), z_index = 0 },
        style = {
            font_size = 11,
            color = "#FFFFFF",
            align = "right",
        },
    }),
    output = {
        background = container.output:element({
            id = "background_output", type = "panel",
            rect = { unit = "px", x = 0, y = 0, w = 440, h = 310 },
            props = { z_index = 0 },
            style = {
                bg = "#080E12",
            },
        }),
        labelTitle = container.output:element({
            id = "labe_title_output", type = "label",
            rect = { unit = "px", x = 4, y = 0, w = 114, h = 17 },
            props = { text = "TERMINAL OUTPUT", z_index = 0 },
            style = {
                font_size = 11,
                color = "#67C896",
                align = "left",
            },
        }),
        scrollView = container.output:element({
            id = "scrollView_output", type = "scrollview",
            rect = { unit = "px", x = 0, y = 26, w = 440, h = 284 },
            props = {
                content_height = "500" --Hauteur totale du contenu déroulable en pixels (par défaut 500)
            },
            style = {
                bg = "#080E12",
                scrollbar_bg = "#1E293B", --Couleur de la piste de la barre de défilement
                scrollbar_handle = "#475569", --Couleur de la poignée de la barre de défilement
                scroll_speed = "30", --Sensibilité au défilement (par défaut 20)
                padding_bottom = 20, --Rembourrage supplémentaire en bas du contenu (par défaut 20)
            },
        })
    },
    input = {
        background = container.input:element({
            id = "background_input", type = "panel",
            rect = { unit = "px", x = 0, y = 0, w = 440, h = 65 },
            props = { z_index = 0 },
            style = {
                bg = "#080E12",
            },
        }),
        title = container.input:element({
            id = "label_title_input", type = "label",
            rect = { unit = "px", x = 5, y = 0, w = 102, h = 17 },
            props = { text = "COMMAND INPUT", z_index = 0 },
            style = {
                font_size = 11,
                color = "#67C896",
                align = "left",
            },
        }),
        accessLevel = container.input:element({
            id = "label_access_level", type = "label",
            rect = { unit = "px", x = 5, y = 33, w = 65, h = 17 },
            props = { text = level .. ">", z_index = 0 },
            style = {
                font_size = 11,
                color = "#67C896",
                align = "right",
            },
        }),
        inputText = container.input:element({
            id = "input_text", type = "textinput",
            rect = { unit = "px", x = 75, y = 30, w = 350, h = 23 },
            props = {
                value = "",
                placeholder = "Entrer votre commande ...",
                title = "Entrer votre commande",
            },
            style = {
                bg = "#0B2536",
                text = "#000000",
                placeholder_color = "#FF0000",
                font_size = 14,
            },
            on_change = function(value, player)
            end
        })
    },
}


----------------------------
-- Définition des function
----------------------------

