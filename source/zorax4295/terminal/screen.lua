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

-----A faire
--[[
- Rajouter le system dans la fonction addLine qui permet de supprimer les ligne qui depasse la    outputScrollViewDef.maxContentHeight  soit 5000 au moment de l'ecriture du commentaire
]]

--region-------------Format des données a envoyer dans les fonction réseau---------------
--#region Envoyer une commande au programme maitre
--[[
sujet : "cmd/send"
Valeur a envoyer : {
    userName = string,    --Pseudo du joueur connecter et qui execute la commande
    userLevel = integer,  --Level du joueur qui est connecter et qui execute la commande
    command = string,     --Commande avec ses argumument tapez par le joueur
}
Valeur de retour : {
    printLineList = {"ligne afficher dans output 1", "ligne afficher dans output 2" }
}
]]
--#endregion
--#endregion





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
local levelList = {
    user = "user",
    moderator = "moderator",
    admin = "admin",
    root = "root",
}
local level = levelList.user
local userAuthorizationProgramName = "IC Housing User Authorisation"
local terminalMaitreName = "IC Housing terminal"
--Determine les parametre dans la scrollView
local outputScrollViewDef = {
    lineCount = 0,
    fontSize = 11,
    lineSpacing = 2,

    contentHeight = 0,
    maxContentHeight = 5,
    margeDroite = 10, --Espace vide entre la fin de la zone de texte et la poigné de la scroll view sur la droite
    margeGauche = 10, --Espace vide entre l'origine X de la scrollView et l'origine X du label

    lines = {}
}
local userConnexionInfo = {
    userName = "",
    userLevel = 0,
}
local addLines
local deleteLine
local deleteLines
local elements
local showPopup_notRegistred
local hidePopup_notRegistred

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
    popup_notRegistred = ui.main.surface:element({
        id = "container_popup_not_registred", type = "panel",
        rect = { unit = "px", x = 130, y = 149, w = 200, h = 150 },
        style = { bg = "#00000000" }
    }),
}

elements = {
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
        rect = { unit = "px", x = 275, y = 12, w = 180, h = 18 },
        props = { text = "Déconnecter" .. system.utils.color("Yellow", userConnexionInfo.userName), z_index = 0 },
        style = {
            font_size = 11,
            color = "#FFFFFF",
            align = "right",
        },
    }),
    buttonConnectDisconect = ui.main.surface:element({
        id = "button_connect_disconect", type = "button",
        rect = { unit = "px", x = 345, y = 34, w = 105, h = 15 },
        props = { text = "Se connecter", z_index = 0 },
        style = { bg = "#338224", text = "#FFFFFF", font_size = 13 },
        on_click = function(playerName)
            if userConnexionInfo.userName == "" then --Connexion
                --#region Requete RPC sujet "AUTH/CHECK"
                ic.net.request(userAuthorizationProgramName, "AUTH/CHECK", {
                        userName = playerName,
                        requiredLevel = 1, --On en a pas besoin on s'en fiche je mais 1 parceque le program d'acces le demande
                    },
                    function(ok, payload, err, fromId, fromName)

                        if not ok then
                            print(system.log.time() .. "h " .. system.log.level("warn") ..
                                " : Erreur réseau dans le sujet " ..
                                system.utils.color("Yellow", "AUTH/CHECK") ..
                                " Erreur : " ..
                                tostring(err)
                            )
                        elseif payload.isSuccess then
                            userConnexionInfo.userName = payload.userName
                            userConnexionInfo.userLevel = payload.userPerm

                            print(system.log.time() .. "h " .. system.log.level("info") .. " : " ..
                                system.utils.color("Yellow", userConnexionInfo.userName) ..
                                " Vient de se connecter, niveau d'accès : " ..
                                system.utils.color("Yellow", tostring(userConnexionInfo.userLevel))
                            )

                            if userConnexionInfo.userLevel == 1 then
                                elements.input.accessLevel:set_props({ text = levelList.user .. ">" })
                            elseif userConnexionInfo.userLevel == 2 then
                                elements.input.accessLevel:set_props({ text = levelList.moderator .. ">" })
                            elseif userConnexionInfo.userLevel == 3 then
                                elements.input.accessLevel:set_props({ text = levelList.admin .. ">" })
                            elseif userConnexionInfo.userLevel == 4 then
                                elements.input.accessLevel:set_props({ text = levelList.root .. ">" })
                            end
                            elements.buttonConnectDisconect:set_props({ text = "Se déconnecter" })
                            elements.buttonConnectDisconect:set_style({ bg = "#842424" })
                            elements.labelConnection:set_props({ text = "Connected : " .. system.utils.color("Yellow", userConnexionInfo.userName) })
                        else
                            if payload.isUserExist == false then
                                showPopup_notRegistred(payload.userName)
                            end
                            print(system.log.time() .. "h " .. system.log.level("warn") .. " : Impossible de se connecter! Erreur : " .. system.utils.color("Orange", payload.raison))
                        end
                    end,
                    10
                )
                --#endregion
            else --Déconexion
                print(system.log.time() .. "h " .. system.log.level("info") .. " : " ..
                    system.utils.color("Yellow", userConnexionInfo.userName) ..
                    " Vient de se déconnecter"
                )
                userConnexionInfo.userName = ""
                userConnexionInfo.userLevel = 0

                elements.input.accessLevel:set_props({ text = "not access>" })
                elements.buttonConnectDisconect:set_props({ text = "Se connecter" })
                elements.buttonConnectDisconect:set_style({ bg = "#338224" })
                elements.labelConnection:set_props({ text = "Déconnecter" })
            end
        end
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
                content_height = "0" --Hauteur totale du contenu déroulable en pixels (par défaut 500)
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
            props = { text = "not access>", z_index = 0 },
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
                if userConnexionInfo.userName == player then
                    ic.net.request(terminalMaitreName, "cmd/send", {
                        userName = userConnexionInfo.userName,
                        userLevel = userConnexionInfo.userLevel,
                        command = value,
                    },
                        function(ok, payload, err, fromId, fromName)
                            if not ok then
                                print(system.log.time() .. "h " .. system.log.level("warn") .. " : Erreur réseau cmd/send : " .. tostring(err))
                                return
                            end
                            --#region Gere les type de payload
                            if type(payload) ~= "table" then
                                print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
                                    system.utils.color("Green", "payload") ..
                                    " n'est pas une table dans le retour du message réseau " ..
                                    system.utils.color("Yellow", "cmd/send")
                                )
                                return
                            elseif type(payload.printLineList) ~= "table" then
                                print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
                                    system.utils.color("Green", "payload.printLineList") ..
                                    " n'est pas une table dans le message réseau " ..
                                    system.utils.color("Yellow", "cmd/send")
                                )
                                return
                            end
                            --#endregion
                            addLines(payload.printLineList)
                        end,
                        10
                    )
                end
            end
        })
    },
    popup_notRegistred = {},
}
local tempAddLineButton = ui.main.surface:element({
    id = "tempAddLineButton", type = "button",
    rect = { unit = "px", x = 0, y = 0, w = 100, h = 30 },
    props = { text = "ajouter line", z_index = 0 },
    style = { bg = "#0334155F172A", text = "#FFFFFF", font_size = 14 },
    on_click = function(playerName)
        addLines({
            "ligne 1",
            "ligne 2",
            "ligne 3",
        })
    end
})
local tempDeleteLineButton = ui.main.surface:element({
    id = "tempDeleteLineButton", type = "button",
    rect = { unit = "px", x = 120, y = 0, w = 100, h = 30 },
    props = { text = "delete line", z_index = 0 },
    style = { bg = "#0334155F172A", text = "#FFFFFF", font_size = 14 },
    on_click = function(playerName)
        deleteLine()
    end
})
local tempDeleteAllLineButton = ui.main.surface:element({
    id = "tempDeleteAllLineButton", type = "button",
    rect = { unit = "px", x = 240, y = 0, w = 120, h = 30 },
    props = { text = "delete all line", z_index = 0 },
    style = { bg = "#0334155F172A", text = "#FFFFFF", font_size = 14 },
    on_click = function(playerName)
        deleteLines()
    end
})

----------------------------
-- Définition des function
----------------------------

--Permet de creer 1 seul ligne dans la scrollView output
local function addLine(text)
    --#region Mesurage de la taille du texte sur la ligne
    --#region Syntaxe
    --[[
        - text : texte à mesurer.
        - maxWidth : largeur maximale en pixels (0 = aucune limite).
        - fontSize : taille de la police (16 par défaut).
        - wrap : active ou désactive le retour automatique à la ligne (true par défaut si maxWidth > 0).
    ]]
    --#endregion
    local textSize = ui.main.surface:measure_text(text, elements.output.scrollView.rect.w - outputScrollViewDef.margeDroite, outputScrollViewDef.fontSize, true)
    --#endregion

    --orine de le ligne donc en haut a gauche de la ligne la ou elle commence
    local origin_y = outputScrollViewDef.contentHeight
    --Nombre de ligne actuellement contenue dans la scrollViewAprès ajout de la nouvelle ligne
    outputScrollViewDef.lineCount = outputScrollViewDef.lineCount + 1
    --id de la nouvelle ligne
    local id = "terminal_line_output_" .. outputScrollViewDef.lineCount

    -- Création de la ligne
    outputScrollViewDef.lines[outputScrollViewDef.lineCount] = elements.output.scrollView:element({
        id = id, type = "label",
        rect = {
            unit = "px",
            x = outputScrollViewDef.margeGauche,
            y = origin_y,
            w = elements.output.scrollView.rect.w - outputScrollViewDef.margeDroite - outputScrollViewDef.margeGauche,
            h = textSize.h
        },
        props = { text = text, z_index = 1 },
        style = {
            font_size = outputScrollViewDef.fontSize,
            color = "#FFFFFF",
            align = "left",
        },
    })

    outputScrollViewDef.contentHeight = outputScrollViewDef.contentHeight + textSize.h + outputScrollViewDef.lineSpacing
    elements.output.scrollView:set_props({ content_height = tostring(outputScrollViewDef.contentHeight) })
end

--[[Permet de créer plusieur ligne dans la scrollView output a partire d'une table

structure de la table : { "texteLine_1", "texteLine_2", ...}]]
---@param lineListe table
addLines = function(lineListe)
    for index, text in ipairs(lineListe) do
        addLine(tostring(text))
    end
end

deleteLine = function ()
    -- Récupérer l'ID de l'élément a supprimer donc le plus ancien
    local id = outputScrollViewDef.lines[1].id
    --Hauteur de la ligne a supprimer
    local h = outputScrollViewDef.lines[1].rect.h


    -- Supprimer l'élément graphique le plus ancien
    ui.main.surface:remove(id)

    -- Supprimer l'entrée de la table et décaler les index
    table.remove(outputScrollViewDef.lines, 1)

    -- Décrémenter le compteur
    outputScrollViewDef.lineCount = outputScrollViewDef.lineCount - 1

    --#region Déplacement de tout les elements de la liste a cause de la ligne supprimer
    for index, element in ipairs(outputScrollViewDef.lines) do
        local new_y = element.rect.y - h -outputScrollViewDef.lineSpacing
        --element:set_rect({ y = y - h })
        outputScrollViewDef.lines[index] = elements.output.scrollView:element({
            id = element.id,
            type = "label",
            rect = {
                unit = element.rect.unit,
                x = element.rect.x,
                y = new_y,
                w = element.rect.w,
                h = element.rect.h
            },
            props = element.props,
            style = element.style,
        })
    end
end

deleteLines = function ()
    for index, element in ipairs(outputScrollViewDef.lines) do
        local id = element.id
        ui.main.surface:remove(id)
    end

    outputScrollViewDef.lineCount = 0
    outputScrollViewDef.contentHeight = 0
    outputScrollViewDef.lines = {}
    elements.output.scrollView:set_props({ content_height = tostring(outputScrollViewDef.contentHeight) })
end

---@param userName string
showPopup_notRegistred = function (userName)
    elements.popup_notRegistred.shadow = ui.main.surface:element({
        id = "shadow", type = "panel",
        rect = { unit = "px", x = 0, y = 0, w = w, h = h },
        props = { z_index = 1 },
        style = {
            bg = "#000000E6",
        },
    })

    elements.popup_notRegistred.background = container.popup_notRegistred:element({
        id = "background_popup_not_registred", type = "panel",
        rect = { unit = "px", x = 0, y = 0, w = 200, h = 150 },
        props = { z_index = 2 },
        style = {
            bg = "#FFFFFF",
        },
    })

    elements.popup_notRegistred.message = container.popup_notRegistred:element({
        id = "label_popup_not_registred_message", type = "label",
        rect = { unit = "px", x = 5, y = 17, w = 190, h = 75 },
        props = { text = "Désolé " .. tostring(userName) .. ", vous n'êtes pas encore enregistré. Demandez un accès au propriétaire de la partie.", z_index = 2 },
        style = {
            font_size = 14,
            color = "#000000",
            align = "center",
        },
    })

    elements.popup_notRegistred.buttonOk = container.popup_notRegistred:element({
        id = "button_popup_not_registred_ok", type = "button",
        rect = { unit = "px", x = 55, y = 119, w = 90, h = 20 },
        props = { text = "J'ai compris", z_index = 2 },
        style = { bg = "#0D489E", text = "#FFFFFF", font_size = 14 },
        on_click = function(playerName)
            hidePopup_notRegistred()
        end
    })
end

hidePopup_notRegistred = function ()
    ui.main.surface:remove("shadow")
    ui.main.surface:remove("background_popup_not_registred")
    ui.main.surface:remove("label_popup_not_registred_message")
    ui.main.surface:remove("button_popup_not_registred_ok")
    elements.popup_notRegistred = {}
end


----------------------------
-- Définition des function réseaux
----------------------------

local function cmdResult(fromId, fromName, payload)
    --#region Gere les type de payload
    if type(payload) ~= "table" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload") ..
            " n'est pas une table dans le retour du message réseau " ..
            system.utils.color("Yellow", "cmd/result")
        )
        return
    elseif type(payload.printLineList) ~= "table" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload.printLineList") ..
            " n'est pas une table dans le message réseau " ..
            system.utils.color("Yellow", "cmd/result")
        )
        return
    end
    --#endregion
    addLines(payload.printLineList)
end
ic.net.listen("cmd/result", cmdResult)