--region--------------------Schéma d'encodage des utilisateur-------------------------
--[[
| 0-? | USER_NAME | BYTE_? |
| 0-? | USER_NAME | BYTE_? |
| 0-? | USER_NAME | BYTE_? |
| 0-? | USER_PERM | BYTE_? |

La memoire interne a une capacité de 512 adress

sauvgarde des utilisateur disponible sous le sujet "userPerms/userName"
--]]
--endregion------------------------------------------------------------------------------


----------------------------
-- import de la librairie
----------------------------

local system = require("system")



----------------------------
-- Définition des données
----------------------------

local LT = ic.enums.LogicType

--Liste les diffenrent niveau d'accès disponible
local accessLevelList = {
    user = {
        string = "USER",
        level = 1,
        comment = "Utilisateur standart"
    },
    moderator = {
        string = "MODERATOR",
        level = 2,
        comment = "Utilisateur standart"
    },
    admin = {
        string = "ADMIN",
        level = 3,
        comment = "Utilisateur standart"
    },
    root = {
        string = "ROOT",
        level = 4,
        comment = "Utilisateur standart"
    },
}

----------------------------
-- Définition des function
----------------------------

---@param userName string Pseudo de l'utilisateur
---@param userPerm integer Niveau d'accréditation (1 à 4)
local function saveUserPerm(userName, userPerm)
    local userData = {
        userName = userName,
        userPerm = userPerm,
    }

    local isOk, valueOrError = pcall(util.json.encode, userData)
    if isOk then
        ic.persist.set("userPerms/" .. userName, valueOrError)
    else
        print(system.log.time() .. "h " .. system.log.level("fatal") .. " : Echec de la sauvgarde des données")
        error(valueOrError)
    end
end


-----------------------------------------------------
-- reception message réseau
-----------------------------------------------------

ic.net.register("AUTH/REGISTER", function(payload, fromId, fromName)
    --#region Gere les type de payload
    if type(payload) ~= "table" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload") ..
            " n'est pas une table dans le message réseau " ..
            system.utils.color("Yellow", "AUTH/CHECK")
        )
        --#endregion
        return {
            isSuccess = false,
            raison = "payload n'est pas une table dans le message réseau AUTH/CHECK",
        }
    elseif type(payload.userName) ~= "string" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload.userName") ..
            " n'est pas un string dans le message réseau " ..
            system.utils.color("Yellow", "AUTH/CHECK")
        )
        --#endregion
        return {
            isSuccess = false,
            raison = "payload.userName n'est pas un string dans le message réseau AUTH/CHECK",
        }
    elseif type(payload.level) ~= "number" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload.level") ..
            " n'est pas un nombre dans le message réseau " ..
            system.utils.color("Yellow", "AUTH/CHECK")
        )
        --#endregion
        return {
            isSuccess = false,
            raison = "payload.level n'est pas un nombre dans le message réseau AUTH/CHECK",
        }
    end
    --#endregion

    --Test si le level est bien compris entre 1 et 4 et est bien un nombre entier
    if payload.level % 1 ~= 0 or not system.utils.inRangeAbsolute(1, 4, payload.level) then
        return {
            isSuccess = false,
            raison = "payload.level n'est pas dans la plage [1-4] dans le message réseau " .. system.utils.color("Yellow", "AUTH/CHECK") .. " Valeur attendue 1-2-3-4",
        }
    end

    saveUserPerm(payload.userName, payload.level)
    return {
        isSuccess = true,
        raison = "",
    }
end)

ic.net.register("AUTH/CHECK", function(payload, fromId, fromName)
    
    return
end)



while true do
    yield()
end