----------------------------
-- import de la librairie
----------------------------

local system = require("system")



----------------------------
-- Définition des données
----------------------------

--Liste les diffenrent niveau d'accès disponible
local accessLevelList = {
    user = {
        string = "USER",
        comment = "Utilisateur standart"
    },
    moderator = {
        string = "MODERATOR",
        comment = "Utilisateur standart"
    },
    admin = {
        string = "ADMIN",
        comment = "Utilisateur standart"
    },
    root = {
        string = "ROOT",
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
    return
end)



while true do
    yield()
end