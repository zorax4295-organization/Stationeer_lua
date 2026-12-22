--region--------------------Schéma d'encodage des utilisateur-------------------------
--[[
| 0-? | USER_NAME | BYTE_? |
| 0-? | USER_PERM | BYTE_? |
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

local function encodeUserPerm()
end


-----------------------------------------------------
-- reception message réseau
-----------------------------------------------------

ic.net.register("AUTH/CHECK", function(payload, fromId, fromName)
    --#region Gere les type de payload
    if type(payload) ~= "table" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " .. system.utils.color("Green", "payload") .. " n'est pas une table dans le message réseau " .. system.utils.color("Yellow", "AUTH/CHECK"))
    elseif type(payload.userName) ~= "string" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " .. system.utils.color("Green", "payload.userName") .. " n'est pas une string dans le message réseau " .. system.utils.color("Yellow", "AUTH/CHECK"))
    elseif type(payload.level) ~= "number" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " .. system.utils.color("Green", "payload.level") .. " n'est pas un nombre dans le message réseau " .. system.utils.color("Yellow", "AUTH/CHECK"))
    end
    --#endregion

    encodeUserPerm()
    return
end)



while true do
    yield()
end