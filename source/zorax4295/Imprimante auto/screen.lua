----------------------------------Explication du programme--------------------------------------
-- Se système est conçus pour s'afficher sur cette écran : ModularDeviceConsole
-- La taille de l'écran est de : w=460px | h=460px
-- L'angle des bordure de l'ecran est de 58°
-- Cette écran à été dimmensionné avec : https://www.figma.com
---------------------------------------Objectif-------------------------------------------------

---------------------------------------Réseaux--------------------------------------------------
-- "printer" .. printerName .. "/request/add" 	           Demande l'ajout d'un élément
-- "printer" .. printerName .. "/request/remove"            Demande la suppresion d'un element
-- "printer" .. printerName .. "/request/start"             Demande le démarage de l'impression
-- "printer" .. printerName .. "/request/stop"              Demande l'arrêt de l'impression
-- "printer" .. printerName .. "/event/element_added"       Renvoie le prefabName ainssi que la quantité de l'élement ajouter
-- "printer" .. printerName .. "/event/element_removed"     Retour du programme maitre pour supprimer un element
-- Payload renvoyer : { recipeHash = recipeHash, quantity = quantity }

-- "printer" .. printerName .. "/event/element_total_quantity"       Renvoie la quantité total d'objet à crafter ainssi que son décompte lors du craft
-- "printer" .. printerName .. "/event/quantity_restante"            Renvoie la quantité restante d'objet a crafter lorsque l'imprimante est en run au total
-- "printer" .. printerName .. "/event/state_changed"                Renvoie le currentState du programme maitre
-- "printer" .. printerName .. "/event/updateActionButton"           Retour du programme maitre pour actualiser le bouton action
-- "printer" .. printerName .. "/event/progress_ratio"               Retour de la progression total de l'impression
-- "printer" .. printerName .. "/event/manual_usage_changed"         Retour sur est ce que l'imprimante est utiliser en mode manuel
-- "printer" .. printerName .. "/event/restart"                      Fait redemarer le programme de l'ensemble des écran
------------------------------------------------------------------------------------------------

::restart::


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

local state = {
    stop = "STOP",
    run = "RUN",
    done = "DONE",
    empty = "EMPTY",
    usedManualy = "usedManualy",
}
local currentState = state.stop
local url = {
    [state.done] = "https://raw.githubusercontent.com/zorax4295-organization/Stationeer_lua/refs/heads/zorax4295/printer/source/zorax4295/Imprimante%20auto/image/state_done.png",
    [state.stop] = "https://raw.githubusercontent.com/zorax4295-organization/Stationeer_lua/refs/heads/zorax4295/printer/source/zorax4295/Imprimante%20auto/image/state_stop.png",
    [state.run] = "https://raw.githubusercontent.com/zorax4295-organization/Stationeer_lua/refs/heads/zorax4295/printer/source/zorax4295/Imprimante%20auto/image/state_run.png",
    [state.empty] = "https://raw.githubusercontent.com/zorax4295-organization/Stationeer_lua/refs/heads/zorax4295/printer/source/zorax4295/Imprimante%20auto/image/state_empty.png",
}
local addElement
local printerChipCoreName = "Server Imprimante CPU 1" --Nom de l'IC Housing de la puce de la printer
local totalQuantity = 0
local printerNameList = {
    autolathe = "Autolathe",
    electronics = "Electronics",
    hydraulic = "Hydraulic",
    rocket = "Rocket",
}
local printerName = printerNameList.autolathe
local restartDemended = false



-----------------------------------------------------
-- Construction des ui
-----------------------------------------------------

--Permet l'imbriquation d'elements dans des container
local container = {
    progress = ui.main.surface:element({
        id = "container_main_progress", type = "panel",
        rect = { unit = "px", x = 15, y = 358, w = w, h = 35 },
        style = { bg = "#00000000" }
    }),
    liste = ui.main.surface:element({
        id = "container_main_list", type = "panel",
        rect = { unit = "px", x = 15, y = 111, w = 290, h = 200 },
        style = { bg = "#00000000" }
    }),
}
--Contien des sous container imbriqué dans des container
local subContainer = {
    list = {
        entete = container.liste:element({
            id = "container_main_list_entete", type = "panel",
            rect = { unit = "px", x = 0, y = 0, w = 290, h = 25 },
            style = { bg = "#00000000" }
        }),
    }
}

local element = {
    background = ui.main.surface:element({
        id = "background", type = "panel",
        rect = { unit = "px", x = 0, y = 0, w = w, h = h },
        props = { z_index = 0 },
        style = {
            bg = "#0F1523",
        },
    }),
    title = ui.main.surface:element({
        id = "label_title", type = "label",
        rect = { unit = "px", x = 18, y = 18, w = 425, h = 24 },
        props = { text = printerName, z_index = 0 },
        style = {
            font_size = 20,
            color = "#FFFFFF",
            align = "center",
        },
    }),
    line_title = ui.main.surface:element({
        id = "line_title", type = "line",
        props = {
            x1 = 0, y1 = 50,
            x2 = 460, y2 = 50,
            z_index = 0,
        },
        style = {
            color = "#FFFFFF", --Arc color
            thickness = 2, --Épaisseur en pixels (2 par défaut)
        },
    }),
    state = ui.main.surface:element({
        id = "state", type = "image",
        rect = { unit = "px", x = 15, y = 58, w = 431, h = 43 },
        props = { url = url["STOP"]},
    }),
    button_delete_element = ui.main.surface:element({
        id = "button_delete_element", type = "button",
        rect = { unit = "px", x = 325, y = 141, w = 114, h = 140 },
        props = { text = "Supprimer", z_index = 0 },
        style = { bg = "#893C47", text = "#FFFFFF", font_size = 16 },
        on_click = function(playerName)
            if currentState == state.stop then
                ic.net.send(printerChipCoreName, "printer" .. printerName .. "/request/remove", true) -- Demander la suppresion d'un élément
            end
        end
    }),
    button_add_element = ui.main.surface:element({
        id = "button_add_element", type = "button",
        rect = { unit = "px", x = 15, y = 318, w = 430, h = 34 },
        props = { text = "Ajouter un élément", z_index = 0 },
        style = { bg = "#4565A8", text = "#FFFFFF", font_size = 16 },
        on_click = function(playerName)
            if currentState == state.stop then
                ic.net.send(printerChipCoreName, "printer" .. printerName .. "/request/add", true) -- Demander l'ajout d'un élément
            end
        end
    }),
    button_action = ui.main.surface:element({
        id = "button_action", type = "button",
        rect = { unit = "px", x = 15, y = 397, w = 430, h = 34 },
        props = { text = "Lancer l’impression", z_index = 0 },
        style = { bg = "#178620", text = "#FFFFFF", font_size = 16 },
        on_click = function(playerName)
            if currentState == state.stop then
                ic.net.send(printerChipCoreName, "printer" .. printerName .. "/request/start", true)

            elseif currentState == state.run then
                ic.net.send(printerChipCoreName, "printer" .. printerName .. "/request/stop", true)
            end
        end
    }),
    progress = {
        label_quantity = container.progress:element({
            id = "label_quantity", type = "label",
            rect = { unit = "px", x = 0, y = 0, w = 119, h = 14 },
            props = { text = "Restant 0/0", z_index = 0 },
            style = {
                font_size = 12,
                color = "#FFFFFF",
                align = "left",
            },
        }),
        label_progress = container.progress:element({
            id = "label_progress", type = "label",
            rect = { unit = "px", x = 316, y = 0, w = 114, h = 14 },
            props = { text = "Progression : 0%", z_index = 0 },
            style = {
                font_size = 12,
                color = "#FFFFFF",
                align = "left",
            },
        }),
        progress_bar = container.progress:element({
            id = "progress_bar", type = "progress",
            rect = { unit = "px", x = 0, y = 14, w = 430, h = 21 },
            props = { value = 0, min = 0, max = 100, direction = "left", z_index = 0 },
            style = {
                bg = "#1E293B", -- Couleur d’arrière-plan du suivi
                fill = "#22C55E", -- Couleur de remplissage de base
            },
        })
    },
    list = {
        list_entete_background = container.liste:element({
            id = "list_entete_background", type = "panel",
            rect = { unit = "px", x = 0, y = 0, w = 290, h = 25 },
            props = { z_index = 0 },
            style = {
                bg = "#2F436F",
            },
        }),

        entete = {
            label_list_object = subContainer.list.entete:element({
                id = "label_list_object", type = "label",
                rect = { unit = "px", x = 0, y = 0, w = 45, h = 25 },
                props = { text = "Objet", z_index = 0 },
                style = {
                    font_size = 12,
                    color = "#FFFFFF",
                    align = "center",
                },
            }),
            label_list_quantity = subContainer.list.entete:element({
                id = "label_list_quantity", type = "label",
                rect = { unit = "px", x = 231, y = 0, w = 59, h = 25 },
                props = { text = "Quantity", z_index = 0 },
                style = {
                    font_size = 12,
                    color = "#FFFFFF",
                    align = "center",
                },
            }),
            line_list_entete = subContainer.list.entete:element({
                id = "line_list_entete", type = "line",
                props = {
                    x1 = 15, y1 = 136,
                    x2 = 305, y2 = 136,
                    z_index = 1,
                },
                style = {
                    color = "#FFFFFF", --Arc color
                    thickness = 2, --Épaisseur en pixels (2 par défaut)
                },
            }),
        },
        scrollView = {
            list_scroll_view_element = container.liste:element({
                id = "list_scroll_view", type = "scrollview",
                rect = { unit = "px", x = 0, y = 25, w = 290, h = 175 },
                props = {
                    content_height = "0" --Hauteur totale du contenu déroulable en pixels (par défaut 500)
                },
                style = {
                    bg = "#1F3055",
                    scrollbar_bg = "#1E293B", --Couleur de la piste de la barre de défilement
                    scrollbar_handle = "#475569", --Couleur de la poignée de la barre de défilement
                    scroll_speed = "30", --Sensibilité au défilement (par défaut 20)
                    padding_bottom = 20, --Rembourrage supplémentaire en bas du contenu (par défaut 20)
                },
            }),
            tableau = {},
        },
    },
    popup_printerUsedManualy = {},
}

----------------------------
-- Définition des functions
----------------------------

--Permet de traiter le prefabName d'un item pour obtenir un nom d'affichage
local function formatItemName(name)
    -- Supprimer les préfixes
    name = string.gsub(name, "^Item", "")
    name = string.gsub(name, "^Structure", "")

    -- Ajouter un espace avant chaque majuscule (sauf la première)
    name = string.gsub(name, "(%u)", " %1")

    -- Supprimer l'espace au début
    name = string.gsub(name, "^ ", "")

    return name
end

--Permet d'ajouter un objet a crafter dans la liste de la scrollView
addElement = function (prefabName, quantity)
    local nIndexInTableau = #element.list.scrollView.tableau
    local hauteurLine = 30 --Hauteur d'une ligne du tableau
    local yDecalage = nIndexInTableau * hauteurLine --Position en hauteur de la ligne du tableau

    -- Actualisation de la hauteur du contenu
    local contentHeight = (nIndexInTableau + 1) * hauteurLine
    element.list.scrollView.list_scroll_view_element:set_props({content_height = tostring(contentHeight)})

    table.insert(element.list.scrollView.tableau, {
        label_object_name = element.list.scrollView.list_scroll_view_element:element({
            id = "label_object_name_" .. nIndexInTableau+1, type = "label",
            rect = { unit = "px", x = 36, y = yDecalage, w = 193, h = 30 },
            props = { text = formatItemName(prefabName), z_index = 0 },
            style = {
                font_size = 12,
                color = "#FFFFFF",
                align = "left",
            },
        }),
        label_object_quantity = element.list.scrollView.list_scroll_view_element:element({
            id = "label_object_quantity_" .. nIndexInTableau+1, type = "label",
            rect = { unit = "px", x = 230, y = yDecalage, w = 60, h = 30 },
            props = { text = tostring(quantity), z_index = 0 },
            style = {
                font_size = 12,
                color = "#FFFFFF",
                align = "center",
            },
        }),
        object_image = element.list.scrollView.list_scroll_view_element:element({
            id = "object_image_" .. nIndexInTableau+1, type = "icon",
            rect = { unit = "px", x = 0, y = yDecalage, w = 30, h = 30 },
            props = { icon_type = "prefab", name = prefabName, z_index = 0 },
            style = { tint = "#FFFFFF"},
        }),
        line_liste_sep = element.list.scrollView.list_scroll_view_element:element({
            id = "line_liste_sep_" .. nIndexInTableau+1, type = "line",
            props = {
                x1 = 0, y1 = yDecalage + 30,
                x2 = 290, y2 = yDecalage + 30,
                z_index = 0,
            },
            style = {
                color = "#FFFFFF", --Arc color
                thickness = 2, --Épaisseur en pixels (2 par défaut)
            },
        }),
    })
end
local function removeElement()
    local nIndexInTableau = #element.list.scrollView.tableau
    local hauteurLine = 30 --Hauteur d'une ligne du tableau

    ui.main.surface:remove("label_object_name_" .. nIndexInTableau)
    ui.main.surface:remove("label_object_quantity_" .. nIndexInTableau)
    ui.main.surface:remove("object_image_" .. nIndexInTableau)
    ui.main.surface:remove("line_liste_sep_" .. nIndexInTableau)

    -- Actualisation de la hauteur du contenu
    local contentHeight = (nIndexInTableau - 1) * hauteurLine
    element.list.scrollView.list_scroll_view_element:set_props({content_height = tostring(contentHeight)})

    table.remove(element.list.scrollView.tableau, nIndexInTableau)
end


----------------------------
-- Définition des functions réseaux
----------------------------

local function element_added(sujet, payload, fromId, fromName, isRetained)
    if type(payload) ~= "table" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Le payload du message réseaux [" .. system.utils.color("Yellow", sujet) .. "] n'est pas de type table")
        return
    end
    addElement(payload.recipeHash, payload.quantity)
end
ic.net.subscribe("printer" .. printerName .. "/event/element_added", element_added)

local function element_removed(sujet, payload, fromId, fromName, isRetained)
    if type(payload) ~= "boolean" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Le payload du message réseaux [" .. system.utils.color("Yellow", sujet) .. "] n'est pas de type boolean")
        return
    end
    removeElement()
end
ic.net.subscribe("printer" .. printerName .. "/event/element_removed", element_removed)

local function update_element_total_quantity(sujet, payload, fromId, fromName, isRetained)
    if type(payload) ~= "number" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Le payload du message réseaux [" .. system.utils.color("Yellow", sujet) .. "] n'est pas de type number")
        return
    end
    totalQuantity = payload
    element.progress.label_quantity:set_props({ text = "Restant " .. totalQuantity .. "/" .. totalQuantity })
end
ic.net.subscribe("printer" .. printerName .. "/event/element_total_quantity", update_element_total_quantity)
local function update_element_quantityRestante(sujet, payload, fromId, fromName, isRetained)
    if type(payload) ~= "number" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Le payload du message réseaux [" .. system.utils.color("Yellow", sujet) .. "] n'est pas de type number")
        return
    end
    local quantity = payload
    element.progress.label_quantity:set_props({ text = "Restant " .. quantity .. "/" .. totalQuantity })
end
ic.net.subscribe("printer" .. printerName .. "/event/quantity_restante", update_element_quantityRestante)
local function update_state(sujet, payload, fromId, fromName, isRetained)
    if type(payload) ~= "string" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Le payload du message réseaux [" .. system.utils.color("Yellow", sujet) .. "] n'est pas de type string")
        return
    end

    currentState = payload
    element.state:set_props({ url = url[currentState] })
end
ic.net.subscribe("printer" .. printerName .. "/event/state_changed", update_state)
local function updateActionButton(sujet, payload, fromId, fromName, isRetained)
    if type(payload) ~= "string" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Le payload du message réseaux [" .. system.utils.color("Yellow", sujet) .. "] n'est pas de type string")
        return
    end

    if payload == "start" then
        element.button_action:set_props({ text = "Lancer l’impression" })
        element.button_action:set_style({ bg = "#178620" })
    elseif payload == "stop" then
        element.button_action:set_props({ text = "Arrêter l’impression" })
        element.button_action:set_style({ bg = "#862020" })
    else
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Argument action dans la fonction updateActionButton non reconnue")
    end
end
ic.net.subscribe("printer" .. printerName .. "/event/updateActionButton", updateActionButton)
local function update_progress_ratio(sujet, payload, fromId, fromName, isRetained)
    if type(payload) ~= "number" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Le payload du message réseaux [" .. system.utils.color("Yellow", sujet) .. "] n'est pas de type number")
        return
    end
    element.progress.progress_bar:set_props({ value = payload })
    element.progress.label_progress:set_props({ text = "Progression : " .. tostring(math.floor(payload)) .. "%" })
end
ic.net.subscribe("printer" .. printerName .. "/event/progress_ratio", update_progress_ratio)
local function setPopupVisibility(sujet, isVisible, fromId, fromName, isRetained)
    if type(isVisible) ~= "boolean" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Le payload du message réseaux [" .. system.utils.color("Yellow", sujet) .. "] n'est pas de type boolean")
        return
    end

    --Permet d'afficher ou non le popup d'utilisation manuel de l'imprimante
    if isVisible then
        element.popup_printerUsedManualy.background = ui.main.surface:element({
            id = "popup_printerUsedManualy_background", type = "panel",
            rect = { unit = "px", x = 0, y = 0, w = 460, h = 460 },
            props = { z_index = 0 },
            style = {
                bg = "#000000B3",
            },
        })
        element.popup_printerUsedManualy.backgroundText = ui.main.surface:element({
            id = "popup_printerUsedManualy_backgroundText", type = "panel",
            rect = { unit = "px", x = 131, y = 184, w = 198, h = 92 },
            props = { z_index = 0 },
            style = {
                bg = "#FFFFFF",
            },
        })
        element.popup_printerUsedManualy.text = ui.main.surface:element({
            id = "popup_printerUsedManualy_text", type = "label",
            rect = { unit = "px", x = 131, y = 184, w = 198, h = 92 },
            props = { text = "L’imprimante est actuellement utilisée en mode manuel", z_index = 0 },
            style = {
                font_size = 16,
                color = "#000000",
                align = "center",
            },
        })
    else
        ui.main.surface:remove("popup_printerUsedManualy_background")
        ui.main.surface:remove("popup_printerUsedManualy_backgroundText")
        ui.main.surface:remove("popup_printerUsedManualy_text")
    end
end
ic.net.subscribe("printer" .. printerName .. "/event/manual_usage_changed", setPopupVisibility)
local function restart(sujet, payload, fromId, fromName, isRetained)
    if type(payload) ~= "boolean" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Le payload du message réseaux [" .. system.utils.color("Yellow", sujet) .. "] n'est pas de type boolean")
        return
    end
    restartDemended = true
end
ic.net.subscribe("printer" .. printerName .. "/event/restart", restart)

while true do
    if restartDemended then
        goto restart
    end
    yield()
end