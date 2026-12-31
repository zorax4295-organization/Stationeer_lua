--region-----------------------Format des données sauvgarde------------------------------
--[[
sauvgarde des utilisateur disponible sous le sujet "userPerms/userName"
{
    userName = userName,
    userPerm = userPerm,
}
--]]
--endregion------------------------------------------------------------------------------
--region-------------Format des données a envoyer dans les fonction réseau---------------
--region Enregistrer un utilisateur
--[[
sujet : "AUTH/REGISTER"
Valeur a envoyer : {
    argsVerified = {
        userName = string,
        userLevel = integer, -- Level a attribuer au joueur Valeur comprise entre 1 et le nombre d'accreditation dans la table accessLevelList
    }
}
Valeur de retour : {
    isSuccess = true, -- Est ce que l'enregistrement a reussie ?
    raison = string, -- Si isSuccess==false alors raison contient le message d'erreur
}
--]]
--endregion

--region Demander si un joueur a l'accreditation necessaire
--[[
sujet : "AUTH/CHECK"
Valeur a envoyer : {
    userName = string,
    requiredLevel = integer, -- Level demander par le programmes Valeur comprise entre 1 et le nombre d'accreditation dans la table accessLevelList
}
Valeur de retour : {
    isSuccess = boolean,       -- Est ce que le programmes a reussie a charger les données utilisateur
    raison = string,           -- Si isSuccess==false alors raison contient le message d'erreur
    userName = string,         -- Contient le pseudo reelement enregistrer
    userPass = boolean,        -- Est ce que le joueur a une accreditation suffisante par rapport a celle demander
    userPerm = integer,        -- Contient l'accreditation reelement enregitrer
    isUserExist = false|nil,   -- Présent UNIQUEMENT si le joueur n'est pas enregistré.
                               -- nil ne veut PAS dire qu'il existe.
                               -- Toujours tester : isUserExist == false
}
--]]
--endregion

--region Demande la suppresion d'un utilisateur
--[[
sujet : "AUTH/CHECK"
Valeur a envoyer : userName -- un string
Valeur de retour : {
    isSuccess = isSuccess, -- Est ce que la suppresion de l'utilisateur à reussie
    isUserExist = isUserExist, -- Est ce que l'utilisateur existe avant la tentative de suppresion
    raison = string, -- Si isSuccess==false ou isUserExist==false alors raison contient le message d'erreur
}
--]]
--endregion

--region demander la liste des different acreditation enregistrer attention se n'est pas la liste des utilisateur et leur level
--[[
sujet : "get/accessLevelList"
Valeur a envoyer : nil
Valeur de retour : accessLevelList
--]]
--endregion
--endregion------------------------------------------------------------------------------


----------------------------
-- import de la librairie
----------------------------

local system = require("system")



----------------------------
-- Définition des données
----------------------------

local terminalProgramName = "IC Housing terminal"
local userAuthorizationProgramName = "IC Housing User Authorisation"
--Liste les diffenrent niveau d'accès disponible
local accessLevelList = {
    {
        string = "USER",
        level = 1,
        comment = "Accès aux fonctionnalités de base"
    },
    {
        string = "MODERATOR",
        level = 2,
        comment = "Accès aux fonctions de gestion des programmes non critiques"
    },
    {
        string = "ADMIN",
        level = 3,
        comment = "Accès aux fonctions de gestion des programmes critiques"
    },
    {
        string = "ROOT",
        level = 4,
        comment = "Accès complet à l'ensemble des programmes et fonctionnalités"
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
        return {
            isSuccess = true,
            raison = "",
        }
    else
        print(system.log.time() .. "h " .. system.log.level("fatal") .. tostring(valueOrError))
        return {
            isSuccess = false,
            raison = tostring(valueOrError),
        }
    end
end
---@param userName string
local function loadUserPerm(userName)
    if not ic.persist.has("userPerms/" .. userName) then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Echec du chargement des donnés, le joueur " .. system.utils.color("Yellow", userName) .. " n'existe pas")
        return {
            isSuccess = false,
            isUserExist = false,
            raison = "Echec du chargement des données, le joueur " .. system.utils.color("Yellow", userName) .. " n'existe pas",
            userName = userName,
            userPass = false,
            userPerm = 0,
        }
    end

    local rawData = ic.persist.get("userPerms/" .. userName)
    if type(rawData) ~= "string" then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Echec du chargement des donnés, les données obtenue ne sont pas de type string")
        return {
            isSuccess = false,
            raison = "Echec du chargement des données, les données obtenue ne sont pas de type string",
            userName = userName,
            userPass = false,
            userPerm = 0,
        }
    end

    local isOk, data = pcall(util.json.decode, rawData)

    if not isOk then
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Echec du chargement des données, erreur : " .. system.utils.color("Yellow", data))
        return {
            isSuccess = false,
            raison = tostring(data),
            userName = userName,
            userPass = false,
            userPerm = 0,
        }
    end
    return {
        isSuccess = true,
        raison = "",
        userName = data.userName,
        userPass = false,
        userPerm = data.userPerm,
    }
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
            system.utils.color("Yellow", "AUTH/REGISTER")
        )
        --#endregion
        return {
            isSuccess = false,
            raison = "payload n'est pas une table dans le message réseau AUTH/REGISTER",
        }
    elseif type(payload.argsVerified) ~= "table" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload.argsVerified") ..
            " n'est pas une table dans le message réseau " ..
            system.utils.color("Yellow", "AUTH/REGISTER")
        )
        --#endregion
        return {
            isSuccess = false,
            raison = "payload.argsVerified n'est pas une table dans le message réseau AUTH/REGISTER",
        }
    elseif type(payload.argsVerified.userName) ~= "string" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload.argsVerified.userName") ..
            " n'est pas un string dans le message réseau " ..
            system.utils.color("Yellow", "AUTH/REGISTER")
        )
        --#endregion
        return {
            isSuccess = false,
            raison = "payload.argsVerified.userName n'est pas un string dans le message réseau AUTH/REGISTER",
        }
    elseif type(payload.argsVerified.userLevel) ~= "number" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload.argsVerified.userLevel") ..
            " n'est pas un nombre dans le message réseau " ..
            system.utils.color("Yellow", "AUTH/REGISTER")
        )
        --#endregion
        return {
            isSuccess = false,
            raison = "payload.argsVerified.userLevel n'est pas un nombre dans le message réseau AUTH/REGISTER",
        }
    end
    --#endregion

    --Test si le level est bien compris entre 1 et 4 et est bien un nombre entier
    if payload.argsVerified.userLevel % 1 ~= 0 or not system.utils.inRangeAbsolute(1, #accessLevelList, payload.argsVerified.userLevel) then
        local raison = "payload.userLevel n'est pas dans la plage [1-" .. #accessLevelList .. "] dans le message réseau " .. system.utils.color("Yellow", "AUTH/REGISTER")
        return {
            isSuccess = false,
            raison = raison,
            printLineList = { raison },
        }
    end

    local retour = saveUserPerm(payload.argsVerified.userName, payload.argsVerified.userLevel)
    if not retour.isSuccess then
        return {
            isSuccess = false,
            raison = retour.raison,
            printLineList = { retour.raison },
        }
    end

    return {
        isSuccess = true,
        raison = "",
        printLineList = { "Utilisateur " .. payload.argsVerified.userName .. " enregistré au niveau " .. payload.argsVerified.userLevel },
    }
end)

ic.net.register("AUTH/CHECK", function(payload, fromId, fromName)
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
            userName = "",
            userPass = false,
            userPerm = 0,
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
            userName = "",
            userPass = false,
            userPerm = 0,
        }
    elseif type(payload.requiredLevel) ~= "number" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "payload.requiredLevel") ..
            " n'est pas un nombre dans le message réseau " ..
            system.utils.color("Yellow", "AUTH/CHECK")
        )
        --#endregion
        return {
            isSuccess = false,
            raison = "payload.requiredLevel n'est pas un nombre dans le message réseau AUTH/CHECK",
            userName = "",
            userPass = false,
            userPerm = 0,
        }
    end
    --#endregion

    --Test si le level est bien compris entre 1 et 4 et est bien un nombre entier
    if payload.requiredLevel % 1 ~= 0 or not system.utils.inRangeAbsolute(1, #accessLevelList, payload.requiredLevel) then
        return {
            isSuccess = false,
            raison = "payload.requiredLevel n'est pas dans la plage [1-" .. #accessLevelList .. "] dans le message réseau " .. system.utils.color("Yellow", "AUTH/CHECK"),
            userName = "",
            userPass = false,
            userPerm = 0,
        }
    end

    local retour = loadUserPerm(payload.userName)
    if not retour.isSuccess then
        return retour
    end

    return {
        isSuccess = true,
        raison = "",
        userName = retour.userName,
        userPass = retour.userPerm >= payload.requiredLevel,
        userPerm = retour.userPerm,
    }
end)
ic.net.register("AUTH/DELETE", function(userName, fromId, fromName)
    if type(userName) ~= "string" then
        --#region log
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
            system.utils.color("Green", "userName") ..
            " n'est pas un string dans le message réseau " ..
            system.utils.color("Yellow", "AUTH/DELETE")
        )
        --#endregion
        return {
            isSuccess = false,
            raison = "userName n'est pas un string dans le message réseau AUTH/DELETE",
        }
    end

    local isUserExist = ic.persist.has("userPerms/" .. userName)
    if not isUserExist then
        return {
            isSuccess = true,
            isUserExist = isUserExist,
            raison = "L'utilisateur n'existe pas",
        }
    end

    local isSuccess = ic.persist.delete("userPerms/" .. userName)
    if not isSuccess then
        return {
            isSuccess = isSuccess,
            isUserExist = isUserExist,
            raison = "Inconnue",
        }
    end

    return {
        isSuccess = isSuccess,
        isUserExist = isUserExist,
        raison = "",
    }
end)
ic.net.register("get/accessLevelList", function(payload, fromId, fromName)
    return accessLevelList
end)


----------------------------
-- Initialisation de user authorization
-- Envoie des definition des command au terminal
----------------------------

local function init()
    --#region enregistre la cmd register aupres du terminal
    ic.net.request(terminalProgramName, "cmd/register", {
        name = "auth_register",           -- Nom de la commande
        description = "Enregistre un joueur avec une acréditation",    -- Description de la commande
        level = 4,         -- Niveau nécessaire pour exécuter la commande
                                -- Valeur comprise entre 1 et le nombre d'accréditations
                                -- dans la table accessLevelList

        housingName = userAuthorizationProgramName,    -- Nom du programme/housing distant à contacter
        sujet = "AUTH/REGISTER",          -- Sujet réseau à appeler chez le programme distant

        arguments = {                                                       -- dans l'ordre de saisie
            { name = "userName", type = "string", require = true },         -- Liste des arguments de la commande, dans l'ordre de saisie
            { name = "userLevel", type = "number", require = true },        -- Chaque élément contient :
        },                                                                  -- {
    },                                                                      --     name = string,       -- Nom de l'argument
                                                                            --     type = string,       -- Type attendu : string, number ou boolean
                                                                            --     require = boolean,   -- Indique si l'argument est obligatoire
                                                                            -- }
        function(ok, payload, err, fromId, fromName)

            if not ok then
                print(system.log.time() .. "h " .. system.log.level("warn") .. " : Erreur réseau cmd/register : " .. tostring(err))
                return
            end
            print(system.log.time() .. "h " .. system.log.level("debug") .. " : payload.raison : " .. tostring(payload.raison))
            --#region Gere les type de payload
            if type(payload) ~= "table" then
                print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
                    system.utils.color("Green", "payload") ..
                    " n'est pas une table dans le retour du message réseau " ..
                    system.utils.color("Yellow", "cmd/register")
                )
                return
            elseif type(payload.isSuccess) ~= "boolean" then
                print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
                    system.utils.color("Green", "payload.isSuccess") ..
                    " n'est pas un boolean dans le message réseau " ..
                    system.utils.color("Yellow", "cmd/register")
                )
                return
            elseif type(payload.raison) ~= "string" then
                print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
                    system.utils.color("Green", "payload.raison") ..
                    " n'est pas un string dans le message réseau " ..
                    system.utils.color("Yellow", "cmd/register")
                )
                return
            end
            --#endregion

            if payload.isSuccess then
                print(system.log.time() .. "h " .. system.log.level("info") .. " : Enregistrement de la commande reussis")
            else
                print(system.log.time() .. "h " .. system.log.level("warn") .. " : Echec de l'enregistrement de la commande. Raison : " .. system.utils.color("Yellow", payload.raison))
            end
        end,
        10
    )
    --#endregion
end

local function register_superUser(fromId, fromName, superUserName)
    if fromName ~= terminalProgramName then
        return
    end

    init()

    saveUserPerm(superUserName, 4)
end
ic.net.listen("system/register_superUser", register_superUser)
local function initDemanded(fromId, fromName, payload)
    init()
end
ic.net.listen("system/init_userAuthorization", initDemanded)



while true do
    yield()
end