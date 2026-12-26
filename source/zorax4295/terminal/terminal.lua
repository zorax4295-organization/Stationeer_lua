----------------------------
-- import de la librairie
----------------------------

local system = require("system")



----------------------------
-- Définition des donnés
----------------------------

local commandListExemple = {
    auth_add = {
        name = "auth_add",                                                                          -- ce que le joueur tape, en minuscules
        description = "Ajoute un joueur dans la liste des utilisateur et lui attribue un level",
        level = 4,                                                                                  --Level nécessaire pour executer la commande
        cibleName = "IC Housing User Authorisation",                                                -- nom de l'housing qui execute la commande
        sujet = "AUTH/REGISTER",                                                                    -- sujet à appeler chez lui
        params = {                                                                                  -- dans l'ordre de saisie
            { name = "userName", type = "string", require = true },
            { name = "userLevel", type = "number", require = true },
        },
    }
}
local commandList = commandListExemple


----------------------------
-- Définition des function réseaux
----------------------------

ic.net.register("cmd/send", function(payload, fromId, fromName)
    --#region Gere les type de payload
    if type(payload) ~= "table" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload") ..
            " n'est pas une table dans le message réseau " ..
            system.utils.color("Yellow", "cmd/send")
        )
        --#endregion
        return
    elseif type(payload.userName) ~= "string" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload.userName") ..
            " n'est pas un string dans le message réseau " ..
            system.utils.color("Yellow", "cmd/send")
        )
        --#endregion
        return
    elseif type(payload.userLevel) ~= "number" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload.userLevel") ..
            " n'est pas un nombre dans le message réseau " ..
            system.utils.color("Yellow", "cmd/send")
        )
        --#endregion
        return
    elseif type(payload.command) ~= "string" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload.command") ..
            " n'est pas un string dans le message réseau " ..
            system.utils.color("Yellow", "cmd/send")
        )
        --#endregion
        return
    end
    --#endregion

    --Le nom de la commande
    local premierMot = string.match(payload.command, "%S+")

    if not commandList[premierMot] then
    end

    return {
        printLineList = {}
    }
end)