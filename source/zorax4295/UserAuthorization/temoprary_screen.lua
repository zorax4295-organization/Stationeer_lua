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

local LT = ic.enums.LogicType
local userName = ""
local userLevel
local userAuthorizationProgramName = "UserAuthorisation"


-----------------------------------------------------
-- Construction des ui
-----------------------------------------------------

local elements = {
    background = ui.main.surface:element({
        id = "background", type = "panel",
        rect = { unit = "px", x = 0, y = 0, w = w, h = h },
        props = { z_index = 0 },
        style = {
            bg = "#0F172A",
        },
    }),
    inputUserName = ui.main.surface:element({
        id = "inputUserName", type = "textinput",
        rect = { unit = "px", x = 50, y = 50, w = 200, h = 25 },
        props = {
            value = "",
            placeholder = "Enter pseudo >",
            title = "Enter pseudo",
        },
        style = {
            bg = "#000000",
            text = "#FFFFFF",
            placeholder_color = "#FFFFFF",
            font_size = 12,
        },
        on_change = function(value, player)
            userName = tostring(value)
        end
    }),
    inputUserAccess = ui.main.surface:element({
        id = "inputUserAccess", type = "textinput",
        rect = { unit = "px", x = 50, y = 100, w = 200, h = 25 },
        props = {
            value = "",
            placeholder = "Enter level access >",
            title = "Enter level access",
        },
        style = {
            bg = "#000000",
            text = "#FFFFFF",
            placeholder_color = "#FFFFFF",
            font_size = 12,
        },
        on_change = function(value, player)
            userLevel = tonumber(value)
        end
    }),
    buttonEnvoyer = ui.main.surface:element({
        id = "buttonEnvoyer", type = "button",
        rect = { unit = "px", x = 50, y = 200, w = 100, h = 25 },
        props = { text = "Envoyer", z_index = 0 },
        style = { bg = "#000000", text = "#FFFFFF", font_size = 14 },
        on_click = function(playerName)
            ic.net.request(userAuthorizationProgramName, "AUTH/REGISTER", {
                    userName = userName,
                    userLevel = userLevel,
                },
                function(ok, payload, err, fromId, fromName)
                    if payload.isSuccess then
                        print(system.log.time() .. "h " .. system.log.level("info") .. " : " .. system.utils.color("Green", "Success"))
                    else
                        print(system.log.time() .. "h " .. system.log.level("info") .. " : " .. system.utils.color("Red", "Faill") .. " Raison : " .. payload.raison)
                    end
                end,
                10
            )
        end
    }),
    buttonRequestAccess = ui.main.surface:element({
        id = "buttonRequestAccess", type = "button",
        rect = { unit = "px", x = 200, y = 200, w = 150, h = 25 },
        props = { text = "Demander l'accès", z_index = 0 },
        style = { bg = "#000000", text = "#FFFFFF", font_size = 14 },
        on_click = function(playerName)
            ic.net.request(userAuthorizationProgramName, "AUTH/CHECK", {
                userName = userName,
                requiredLevel = userLevel,
            },
                function(ok, payload, err, fromId, fromName)
                    if payload.isSuccess then
                        print(system.log.time() .. "h " .. system.log.level("info") .. " : " .. system.utils.color("Green", "Success"))
                        print(system.log.time() .. "h " .. system.log.level("info") .. " : userName : " .. payload.userName)
                        print(system.log.time() .. "h " .. system.log.level("info") .. " : userPass : " .. tostring(payload.userPass))
                        print(system.log.time() .. "h " .. system.log.level("info") .. " : userPerm : " .. tostring(payload.userPerm))
                    else
                        print(system.log.time() .. "h " .. system.log.level("info") .. " : " .. system.utils.color("Red", "Faill") .. " Raison : " .. payload.raison)
                    end
                end,
                10
            )
        end
    }),
    buttonDeleteUser = ui.main.surface:element({
        id = "buttonDeleteUser", type = "button",
        rect = { unit = "px", x = 50, y = 300, w = 150, h = 25 },
        props = { text = "Delete user", z_index = 0 },
        style = { bg = "#000000", text = "#FFFFFF", font_size = 14 },
        on_click = function(playerName)
            ic.net.request(userAuthorizationProgramName, "AUTH/DELETE", userName,
                function(ok, payload, err, fromId, fromName)
                    if not payload.isUserExist then
                        print(system.log.time() .. "h " .. system.log.level("info") .. " : " .. system.utils.color("Red", "Faill") .. " Raison : " .. payload.raison)
                    elseif payload.isSuccess then
                        print(system.log.time() .. "h " .. system.log.level("info") .. " : " .. system.utils.color("Green", "Success"))
                    else
                        print(system.log.time() .. "h " .. system.log.level("info") .. " : " .. system.utils.color("Red", "Faill") .. " Raison : " .. payload.raison)
                    end
                end,
                10
            )
        end
    })
}

while true do
    yield()
end