--A faire
--Asembleur d'arguments en string
--Commande help
--Commande pour supprimer une commande existante
--Permsistance des commande
--Ajouter un system de superutilisateur via le init du terminal on nous demande d'enregistrer le pseudo du superUtilisateur avec confirmation


--region-------------Format des données a envoyer dans les fonction réseau---------------
--region Envoyer une commande au terminal maître
--[[
sujet : "cmd/send"
Valeur a envoyer : {
    userName = string,       -- Pseudo du joueur connecter et qui execute la commande
    userLevel = integer,     -- Level du joueur qui est connecter et qui execute la commande
    command = string,        -- Commande saisie par le joueur avec ses arguments
}
Valeur de retour : {
    printLineList = {                       -- Liste des lignes de texte à afficher sur le terminal
        "ligne 1 afficher dans output",
        "ligne 2 afficher dans output"
    },
}
--]]
--endregion

--#region Envoyer l'info a user auth comme quoi le terminal est present et que il peut enregistrer ses cmd aupres du terminal et demande d'acrediter le super user
--[[
sujet : "system/register_superUser"
Valeur a envoyer : superUserName
]]
--#endregion

--#region Demande au programme user auth de s'initialisé
--[[
sujet : "system/init_userAuthorization"
Valeur a envoyer : nil
]]
--#endregion

--region Enregistrer une nouvelle commande sur le terminal maître
--[[
sujet : "cmd/register"
Valeur a envoyer : {
    name = string,           -- Nom de la commande
    description = string,    -- Description de la commande
    level = integer,         -- Niveau nécessaire pour exécuter la commande
                             -- Valeur comprise entre 1 et le nombre d'accréditations
                             -- dans la table accessLevelList

    housingName = string,    -- Nom du programme/housing distant à contacter
    sujet = string,          -- Sujet réseau à appeler chez le programme distant

    arguments = table,       -- Liste des arguments de la commande, dans l'ordre de saisie
                             -- Chaque élément contient :
                             -- {
                             --     name = string,       -- Nom de l'argument
                             --     type = string,       -- Type attendu : string, number ou boolean
                             --     require = boolean,   -- Indique si l'argument est obligatoire
                             -- }
}
Valeur de retour : {
    isSuccess = boolean,     -- Est-ce que l'enregistrement de la commande a réussi ?
    raison = string,         -- Contient le message d'erreur ou un string vide
}
--]]
--endregion


--region Envoyer une requête au programme distant pour exécuter une commande
--[[
sujet : commande.sujet
Exemple : "AUTH/REGISTER"
Valeur a envoyer : {                            -- Table contenant les arguments de la commande convertie dans leur type respectif.
    argsVerified = argsVerified,                -- Sa structure dépend de la commande enregistrée.
    consolTerminalName = consolTerminalName,    -- Exemple pour AUTH/REGISTER :
    consolTerminalId = consolTerminalId,        -- {
}                                               --     userName = string,
                                                --     userLevel = integer,
                                                -- }



Valeur de retour : {
    printLineList = table,   -- Liste des lignes de texte retournées par le programme distant
                             -- pour ne rien afficher dans le terminal il faut retourner : { printLineList = {} } et non pas nil
}
--]]
--endregion

--region Envoyer le résultat de l'exécution au terminal ayant demandé la commande
--Peut aussi servire a juste afficher du texte sur le terminal avant la fin de son execution
--[[
sujet : "screen/print"
Valeur a envoyer : {
    printLineList = table,   -- Liste des lignes de texte à afficher sur le terminal
}
--]]
--endregion
--#endregion
--region--------------------------PROCEDURE DE DEMARRAGE---------------------------------
--[[
===============================================================================
                         PROCEDURE DE DEMARRAGE
===============================================================================

1. Démarrer le programme User Authorization.

2. Démarrer le programme Terminal.

3. Vérifier que le pseudo du superutilisateur est correctement renseigné
   dans la variable superUserName du terminal.

4. Depuis un écran connecté au terminal, exécuter la commande :
      init_terminal

5. Attendre la confirmation de fin d'initialisation.

Le terminal est maintenant opérationnel.

===============================================================================
]]
--#endregion


----------------------------
-- import de la librairie
----------------------------

local system = require("system")



----------------------------
-- Définition des donnés
----------------------------

local userAuthorizationProgramName = "IC Housing User Authorisation"
local superUserName = "zorax4295"
local debugMode = false
local init
--Liste toute les commande existante. Les commande déjà renseigner son uniquement les commande local qui son definit et executer au sein même du program maitre
local commandList = {
    init_terminal = {
        name = "init_terminal",                                                                     -- ce que le joueur tape, en minuscules
        description = "Permet d'executer la fonction init du terminal maitre uniquement",
        level = 4,                                                                                  --Level nécessaire pour executer la commande
        housingName = "",                                                                           -- nom de l'housing qui execute la commande
        sujet = "",                                                                                 -- sujet à appeler chez lui
        arguments = {},                                                                               -- dans l'ordre de saisie
        fonction = function(argsVerified, payload, consolTerminalId, consolTerminalName)    -- commande exécutée par le maître lui-même
            local retourAffichage = init()
            print(system.log.time() .. "h " .. system.log.level("info") .. " : Initialisation Terminée")
            return retourAffichage
        end,
    },
    cls = {
        name = "cls",                                                                     -- ce que le joueur tape, en minuscules
        description = "Efface l'ecran",
        level = 1,                                                                                  --Level nécessaire pour executer la commande
        housingName = "",                                                                           -- nom de l'housing qui execute la commande
        sujet = "",                                                                                 -- sujet à appeler chez lui
        arguments = {},                                                                               -- dans l'ordre de saisie
        fonction = function(argsVerified, payload, consolTerminalId, consolTerminalName)    -- commande exécutée par le maître lui-même
            ic.net.request(consolTerminalId, "cmd/cls", nil,
                function(payload, fromId, fromName)
                end,
                10
            )
            return { printLineList = {} }
        end,
    },
}
local booleanWords = {
    ["true"] = true,
    ["false"] = false,
}
local accessLevelList = {}


----------------------------
-- Définition des function
----------------------------

--Permet de découper toute la chaine de text reçue par le inputText de l'ecran
local function decouper(texte)
    local words = {}
    local mot = ""                      -- le mot en cours de construction
    local entreGuillemets = false

    for i = 1, #texte do
        local c = string.sub(texte, i, i)       -- le caractère numéro i

        if c == '"' then
            entreGuillemets = not entreGuillemets    -- on entre ou on sort
        elseif string.match(c, "%s") and not entreGuillemets then
            if mot ~= "" then
                table.insert(words, mot)        -- mot fini, on le range
                mot = ""
            end
        else
            mot = mot .. c                      -- on ajoute le caractère
        end
    end

    if mot ~= "" then
        table.insert(words, mot)                -- ne pas oublier le dernier
    end

    return words, entreGuillemets
end
--Permet d'envoyer à afficher a tous les ecran du terminal
---@param texte table --Contient la liste des string a afficher comme sa {"", ""}
local function printAllScreen(texte)
    ic.net.broadcast("screen/print", { printLineList = texte })
end

----------------------------
-- Définition des function réseaux
----------------------------

ic.net.register("cmd/send", function(payload, consolTerminalId, consolTerminalName)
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

    --#region Permet de découper tout les argument de la commande et de les ranger séparement dans la table words
    local words, guillemetOuvert = decouper(payload.command)
    if guillemetOuvert then     -- un " n'a pas été fermé
        return { printLineList = { "La syntaxe de la commande n'est pas correcte." } }
    end
    --#region Print de tout les arguments de la commande
    if debugMode then
        for index, mot in ipairs(words) do
            print(system.log.time() .. "h " .. system.log.level("debug") .. " : Mot N°" .. index .. " : \"" .. mot .. "\"")
        end
    end
    --#endregion
    --#endregion

    if not words[1] then --Vérifie que la commande n'est pas une chaine de texte vide
        return { printLineList = {"Commande vide"} }
    end

    --Recupere la table de definition des parametre de la commande actuelement selectioner
    local commande = commandList[string.lower(words[1])]
    if not commande then --Si la commande n'existe pas
        print(system.log.time() .. "h " .. system.log.level("warn") .. " : '" .. words[1] .. "' n’est pas reconnu en tant que commande interne ou externe")
        return { printLineList = {"'" .. words[1] .. "' n’est pas reconnu en tant que commande interne ou externe"} }
    end

    --#region Verifie que le joueur a un level suffisant pour executer la commande
    if not (payload.userLevel >= commande.level) then
        print(system.log.time() .. "h " .. system.log.level("warn") ..
            " : Le level de " ..
            system.utils.color("Yellow", payload.userName) ..
            " est insuffisant pour executer la commande : " ..
            system.utils.color("Yellow", commande.name)
        )
        return { printLineList = { "Niveau d'accès insuffisant. Niveau requis : " .. commande.level } }
    end
    --#endregion

    local erreurSyntaxe = { printLineList = { "La syntaxe de la commande n'est pas correcte." } }
    --#region Vérifie qu'il ne manque aucun argument obligatoire
    for i, argument in ipairs(commande.arguments) do
        if argument.require and words[i + 1] == nil then
            return erreurSyntaxe
        end
    end
    --#endregion

    --#region Vérifie qu'il n'y ai pas trop d'arguments de renseigner
    if #words - 1 > #commande.arguments then
        return erreurSyntaxe
    end
    --#endregion

    --La commande existe
    local argsVerified = {} -- les arguments vérifiés donc convertie dans le bon type, rangés par leur nom
    for i, argumentParam in ipairs(commande.arguments) do
        local value = words[i + 1] --Valeur tapez par le joueur

        --#region Convertion des arguments string vers le type respectif
        if value ~= nil then -- argument facultatif non tapé : on ne touche à rien
            if argumentParam.type == "number" then
                value = tonumber(value)
                if value == nil then      -- la conversion a raté
                    return erreurSyntaxe
                end
            elseif argumentParam.type == "boolean" then
                value = booleanWords[string.lower(value)] --Convertie le string en boolean
                if value == nil then    -- mot absent de la table
                    return erreurSyntaxe
                end
            end
        end
        --#endregion

        argsVerified[argumentParam.name] = value
    end

    if commande.fonction then    -- commande locale au maître dans se cas pas d'envoie sur le réseaux
        return commande.fonction(argsVerified, payload, consolTerminalId, consolTerminalName)
    end

    --#region Envoie d'une requette au client pour qu'il execute la fonction de sa commande
    ic.net.request(commande.housingName, commande.sujet, {
        argsVerified = argsVerified,
        consolTerminalName = consolTerminalName,
        consolTerminalId = consolTerminalId,
    },
        function(ok, payload, err, fromIdClient, fromNameClient)
            local lignes
            if not ok then
                print(system.log.time() .. "h " .. system.log.level("warn") ..
                    " : Erreur dans le retour du message réseau envoyer au client (" ..
                    system.utils.color("Yellow", fromNameClient) ..
                    "). Raison : " ..
                    err
                )
            end

            if ok and type(payload) == "table" and type(payload.printLineList) == "table" then
                lignes = payload.printLineList
            elseif ok and type(payload) == "nil" then
                lignes = {}
            else
                print(system.log.time() .. "h " .. system.log.level("warn") .. " : payload renvoyer par le client incorrect")
                lignes = { "payload renvoyer par le client incorrect dans le message réseaux : " .. system.utils.color("Yellow", "\"" .. commande.sujet) .. "\"" }
            end
            ic.net.send(consolTerminalId, "screen/print", { printLineList = lignes }) --Renvoie des résultat donné par le client sur l'IHM qui a executer la commande
        end,
        10
    )
    --#endregion

    return { printLineList = {} }
end)

ic.net.register("cmd/register", function(payload, fromId, fromName)
    if type(payload) ~= "table"
        or type(payload.name) ~= "string"
        or payload.name == ""
        or string.match(payload.name, "%s") --Test si la commande comporte des espace. Exemple : auth add  cela n'est pas accepter il faudrait : auth_add ou auth/add ect
        or type(payload.description) ~= "string"
        or payload.description == ""
        or type(payload.level) ~= "number"
        or payload.level % 1 ~= 0 --true si level n'est pas un nombre entier
        or not system.utils.inRangeAbsolute(1, #accessLevelList, payload.level)
        or type(payload.housingName) ~= "string"
        or payload.housingName == ""
        or type(payload.sujet) ~= "string"
        or payload.sujet == ""
        or type(payload.arguments) ~= "table"
        or payload.fonction ~= nil    -- seul le maître peut définir des commandes locales
     then
        return { isSuccess = false, raison = "Champ manquant ou de mauvais type" }
    end

    --Test la table payload.arguments afin de vérifiés quelle n'est pas indexer par keyValue mais bien numériquement
    for key, value in pairs(payload.arguments) do
        if type(key) ~= "number"
            or key % 1 ~= 0 --Test si le key est un nombre non entier
            or key < 1
        then
            return { isSuccess = false, raison = "Arguments : index incorrect" }
        end
    end

    --Chaque argument doit avoir un nom et un type connu
    for i, argument in ipairs(payload.arguments) do
        if type(argument) ~= "table"
            or type(argument.name) ~= "string"
            or argument.name == ""
            or type(argument.require) ~= "boolean"
            or (argument.type ~= "string" and argument.type ~= "number" and argument.type ~= "boolean") then
            return { isSuccess = false, raison = "Argument N°" .. i .. " incorrect" }
        end
    end

    --On ne remplace pas la commande d'un autre programme
    local commandExistante = commandList[string.lower(payload.name)]
    if commandExistante and commandExistante.housingName ~= payload.housingName then
        return { isSuccess = false, raison = "Nom de commande déjà utilisé" }
    end

    commandList[string.lower(payload.name)] = payload    -- on l'ajoute à la liste
    return { isSuccess = true, raison = "" }
end)


----------------------------
-- Init du système
----------------------------

--La liste des étapes, exécutées dans l'ordre
local etapesInit = {
    { --Chargement des accréditations
        name = system.log.level("info") .. " Chargement des accréditations",
        action = function(termine)
            --#region demande d'obtention de la liste des acreditation existante
            ic.net.request(userAuthorizationProgramName, "get/accessLevelList", nil,
                function(ok, payload, err, fromId, fromName)
                    if not ok then
                        print(system.log.time() .. "h " .. system.log.level("warn") .. " : Erreur réseau get/accessLevelList : " .. tostring(err))
                        printAllScreen({ system.log.level("warn") .. " : Erreur réseau get/accessLevelList : " .. tostring(err) })
                        termine(false)
                        return
                    end
                    if type(payload) ~= "table" then
                        print(system.log.time() .. "h " .. system.log.level("warn") .. " : " ..
                            system.utils.color("Green", "payload") ..
                            " n'est pas une table dans le retour du message réseau " ..
                            system.utils.color("Yellow", "get/accessLevelList")
                        )
                        printAllScreen({
                            system.log.level("warn") .. " : " ..
                            system.utils.color("Green", "payload") ..
                            " n'est pas une table dans le retour du message réseau " ..
                            system.utils.color("Yellow", "get/accessLevelList")
                        })
                        termine(false)
                        return
                    end

                    accessLevelList = payload

                    termine(true)
                end,
                10
            )
            --#endregion
        end,
    },
    { --Initialisation program user auth
        name = system.log.level("info") .. " Initialisation program user auth",
        action = function (termine)
            ic.net.send(userAuthorizationProgramName, "system/init_userAuthorization", nil)
            termine(true)
        end
    },
}


init = function()
    print(system.log.time() .. "h " .. system.log.level("info") .. " : Initialisation lancée")
    printAllScreen({ system.log.level("info") .. " Initialisation lancée" })

    local function lancerEtape(index)

        --Etape actuel
        local etape = etapesInit[index]

        -- Il n'y a plus d'étape
        if not etape then
            print(system.log.time() .. "h " .. system.log.level("info") .. " : Initialisation terminée")
            printAllScreen({ system.log.level("info") .. " Initialisation terminée" })
            return
        end

        if type(etape.name) ~= "string" then
            print(system.log.time() .. "h " .. system.log.level("warn") .. " : Erreur dans la définition name dans etapesInit")
            etape.name = system.log.level("warn") .. " Étape inconnue"
        end
        if type(etape.action) ~= "function" then
            print(system.log.time() .. "h " .. system.log.level("fatal") .. " : l'action dans etapeInit n'est pas une fonction")
            printAllScreen({ system.log.level("fatal") .. " L'action dans etapeInit n'est pas une fonction" })
            error("L'action dans etapeInit n'est pas une fonction")
        end

        print(system.log.time() .. "h " .. etape.name)
        printAllScreen({ etape.name })

        -- On lance l'action de l'étape
        etape.action(function(ok)

            --Initialisation interrompue
            if not ok then
                print(system.log.time() .. "h " .. system.log.level("warn") .. " : Initialisation interrompue")
                printAllScreen({ system.log.level("warn") .. " Initialisation interrompue" })
                return
            end

            -- On passe à l'étape suivante
            lancerEtape(index + 1)

        end)

    end

    lancerEtape(1) --On lance la premiere étapes

    return { printLineList = {} }
end
printAllScreen({
    "[" .. system.utils.color("Green", "INFO") .. "] Le terminal est en attente d'initialisation.",

    "Pour initialiser le terminal, assurez-vous que le programme " .. system.utils.color("Yellow", "User Authorization")
    .. " est en service, puis exécutez la commande : " .. system.utils.color("Yellow", "init_terminal"),

    "[" .. system.utils.color("Green", "INFO") .. "] Le terminal sera opérationnel une fois l'initialisation terminée."
})

--#region S'assure que le super user est un string valide et l'envoie a user auth
if type(superUserName) ~= "string" or
    superUserName == "" or
    not string.match(superUserName, "%S") or -- Vérifier qu'il contient au moins un caractère non blanc
    string.match(superUserName, "^%s") or -- Vérifier qu'il ne commence ni ne termine par un espace
    string.match(superUserName, "%s$")
then
    print(system.log.time() .. "h " .. system.log.level("fatal") .. " : Le super user n'est pas correctement définit")
    printAllScreen({ system.log.level("fatal") .. " Le super user n'est pas correctement définit" })
    error("Le super user n'est pas correctement définit")
else
    --Permet d'enregistrer le super user au level 4 aupres de user authorization
    ic.net.request(userAuthorizationProgramName, "system/register_superUser", superUserName,
        function(ok, payload, err, fromId, fromName)
            if not ok then
                print(system.log.time() .. "h " .. system.log.level("fatal") .. " : Erreur dans le message réseau system/register_superUser")
                printAllScreen({ system.log.level("fatal") .. " : Erreur dans le message réseau system/register_superUser" })
                error("Erreur dans le message réseau system/register_superUser")
            end
            if type(payload) ~= "table" then
                print(system.log.time() .. "h " .. system.log.level("fatal") .. " : payload dans le retour du message réseau system/register_superUser n'est pas une table")
                printAllScreen({ system.log.level("fatal") .. "payload dans le retour du message réseau system/register_superUser n'est pas une table" })
                error("payload dans le retour du message réseau system/register_superUser n'est pas une table")
            end
            local isSuccess = payload.isSuccess
            local raison = payload.raison

            if type(isSuccess) ~="boolean" then
                print(system.log.time() .. "h " .. system.log.level("fatal") .. " : isSuccess dans le retour du message réseau system/register_superUser n'est pas un boolean")
                printAllScreen({ system.log.level("fatal") .. " isSuccess dans le retour du message réseau system/register_superUser n'est pas un boolean" })
                error("isSuccess dans le retour du message réseau system/register_superUser n'est pas un boolean")
            end
            if type(raison) ~= "string" then
                print(system.log.time() .. "h " .. system.log.level("warn") .. " : raison dans le retour du message réseau system/register_superUser n'est pas un string")
                printAllScreen({ system.log.level("warn") .. " raison dans le retour du message réseau system/register_superUser n'est pas un string" })
                raison = ""
            end

            if isSuccess then
                print(system.log.time() .. "h " .. system.log.level("info") .. " : Enregistrement du super utilisateur reussis")
                printAllScreen({
                    system.log.level("info") .. " Enregistrement du super utilisateur reussis",
                    system.log.level("info") .. " Bienvenue " .. system.utils.color("Yellow", superUserName) .. " Vous avez été automatiquement acréditer au niveau maximal",
                })
            else
                print(system.log.time() .. "h " .. system.log.level("fatal") .. " : Echec de l'enregistrement du super utilisateur. Raison : " .. raison)
                printAllScreen({ system.log.level("fatal") .. " Echec de l'enregistrement du super utilisateur. Raison : " .. raison })
                error("Echec de l'enregistrement du super utilisateur. Raison : " .. raison)
            end
        end,
        10
    )
end
--#endregion