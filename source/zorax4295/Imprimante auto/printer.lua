-------------------------------
-- Configuration
-------------------------------

local system = require("system")

--Liste tout les nom d'imprimante
local printerNameList = {
    autolathe = "Autolathe",
    electronics = "Electronics",
    hydraulic = "Hydraulic",
    rocket = "Rocket",
}
--Nom de l'imprimante choisie
local printerName = printerNameList.autolathe

--- Entrées

local bpStart = ic.find("Button start " .. printerName)
local bpStop = ic.find("Button stop " .. printerName)

--- Sortie

--Liste les different Led display
local displayId = {
    state = ic.find("Display state " .. printerName),
    quantity = ic.find("Display quantity " .. printerName),
    progress = ic.find("Display progress " .. printerName)
}
local printerId = ic.find(printerName)
local stackerId = ic.find("Stacker " .. printerName)
local logicNumPadId = ic.find("Enter quantity " .. printerName)

----------------------------
-- Définition des données
----------------------------

local LT = ic.enums.LogicType
local nextState
local isDebugMode = true
--List les different état du système
local state = {
    stop = "STOP",
    run = "RUN",
    done = "DONE",
    empty = "EMPTY",
    usedManualy = "usedManualy",
}
--Liste les élément dans la liste de craft de la printer 
--
--Structure { recipeHash: string|nil, quantity: number }
local listElementCraft = {}
local totalQuantity = 0 --Quantité total d'objet dans la liste
--Utile dans la state run pour indiquer quelle element de la liste on craft
local currentCraftIndex = 1
--Utile dans la state run pour indiquer quelle quantité de l'element actuel de la liste il reste a crafter
local currentCraftQuantity = 0
local isCrafting = false
--Pourcentage de progression de l'impression au total
local progressRatio = 0
--Quantité d'objet réstant a crafter au total
local quantityRestanteTotal = 0
--Quantité d'objet déjà exporter au total
local totalExportCount = 0
-- Clé : hash du réactif (lu dans le registre 54, signé)
--
-- Valeur : prefab de l'objet à fournir à l'imprimante
local reagentToPrefab = {
    [-666742878]  = -1301215609,  -- Iron        -> ItemIronIngot
    [-1172078909] = -404336834,   -- Copper      -> ItemCopperIngot
    [-409226641]  = 226410516,    -- Gold        -> ItemGoldIngot
    [-1195893171] = -290196476,   -- Silicon     -> ItemSiliconIngot
    [2003628602]  = 1724793494,   -- Hydrocarbon -> ItemCoalOre (le "coal")
    [687283565]   = -929742000,   -- Silver      -> ItemSilverIngot
    [556601662]   = -1406385572,  -- Nickel      -> ItemNickelIngot
    [-2002530571] = 2134647745,   -- Lead        -> ItemLeadIngot
    [-208860272]  = -1516581844,  -- Uranium     -> ItemUraniumOre
    [1331613335]  = -654790771,   -- Steel       -> ItemSteelIngot
    [478264742]   = 502280180,    -- Electrum    -> ItemElectrumIngot
    [-626453759]  = -297990285,   -- Invar       -> ItemInvarIngot
    [1731241392]  = 1058547521,   -- Constantan  -> ItemConstantanIngot
    [-1206542381] = -82508479,    -- Solder      -> ItemSolderIngot
    [-1493155787] = 412924554,    -- Astroloy    -> ItemAstroloyIngot
    [-586072179]  = -787796599,   -- Inconel     -> ItemInconelIngot
    [-500544800]  = -1897868623,  -- Stellite    -> ItemStelliteIngot
    [2019732679]  = 1579842814,   -- Hastelloy   -> ItemHastelloyIngot
    [1787814293]  = 156348098,    -- Waspaloy    -> ItemWaspaloyIngot
}
local ressourceMissingInfo
local checkResourceAvailability
--Permet de ne pas reinitialiser le compteur lorsque l'on rerentre dans la state run de sorte à éviter de recommancer toute la liste de craft
local repriseEmpty = false

-------------------------------
-- STATE MACHINE
-------------------------------

local currentState = state.stop

local stateMachine = {
    [state.stop] = {
        enter = function ()
            system.safe.writeId(displayId.state, LT.Setting, pack_ascii6(state.stop), "Display state " .. printerName)
            system.safe.writeId(displayId.state, LT.Color, 4, "Display state " .. printerName)
            system.safe.writeId(printerId, LT.Activate, 0, "printer " .. printerName)

            mem_clear_id(printerId)

            ic.net.publish("printer" .. printerName .. "/event/state_changed", currentState, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
            ic.net.publish("printer" .. printerName .. "/event/updateActionButton", "start", {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
        end,

        tick = function ()
            local isPrinterUsedManualy = system.utils.toBolean(system.safe.readId(printerId, LT.Activate, printerName))
            if isPrinterUsedManualy then
                return state.usedManualy
            end

            local bpStartIsActivate = system.utils.toBolean(system.safe.readId(bpStart, LT.Activate, "BP Start " .. printerName))
            if bpStartIsActivate then
                return state.run
            end
        end
    },

    [state.run] = {
        enter = function ()
            system.safe.writeId(displayId.state, LT.Setting, pack_ascii6(state.run), "Display state " .. printerName)
            system.safe.writeId(displayId.state, LT.Color, 2, "Display state " .. printerName)

            ic.net.publish("printer" .. printerName .. "/event/state_changed", currentState, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
            ic.net.publish("printer" .. printerName .. "/event/updateActionButton", "stop", {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
            if not repriseEmpty then
                quantityRestanteTotal = totalQuantity
                currentCraftIndex = 1
                currentCraftQuantity = 0
                totalExportCount = 0
                isCrafting = false
            end
            repriseEmpty = false
        end,

        tick = function ()
            local bpStopIsActivate = system.utils.toBolean(system.safe.readId(bpStop, LT.Activate, "BP Stop " .. printerName))
            if bpStopIsActivate then
                system.safe.writeId(bpStop, LT.Open, 0, "Button stop " .. printerName)
                return state.stop
            end

            -- Vérification de la liste
            local element = listElementCraft[currentCraftIndex]
            if element == nil then
                return state.done
            end

            --Initialisation d'un nouvel élément
            if not isCrafting then
                print(system.log.time() .. "h " .. system.log.level("info") .. " : " .. system.utils.color("Purple", "Changement d'element"))
                mem_clear_id(printerId)
                -- Réinitialisation des compteurs de l'imprimante
                system.safe.writeId(printerId, LT.ClearMemory, 1, printerName)
                yield()
                currentCraftQuantity = element.quantity
                local currentCraftHash = element.recipeHash

                -- Instruction waitInstruction OP_CODE = 3
                mem_put_id(printerId, 0, 3)

                -- Encodage de l'instruction EXECUTE RECIPE
                local hashEncoded = bit_sll(currentCraftHash, 16)
                local quantityEncoded = bit_sll(currentCraftQuantity, 8)
                local op_code_executeRecipe = 2
                local instructionEncoded = bit_or(hashEncoded, quantityEncoded)
                instructionEncoded = bit_or(instructionEncoded, op_code_executeRecipe)

                -- Envoi de l'instruction EXECUTE RECIPE
                mem_put_id(printerId, 1, instructionEncoded)

                -- Activation de la lecture des ressources manquantes
                mem_put_id(printerId, 54, 9)

                isCrafting = true
            end

            --Quantité d'objet sortie par l'imprimante pour l'element actuel
            local exportCount = system.safe.readId(printerId, LT.ExportCount, printerName)

            -- Lecture de la progression de l'objet actuellement fabriqué
            local currentItemCompletionRatio = system.safe.readId(printerId, LT.CompletionRatio, printerName)

            -- Un objet vient de sortir (exportCount a changé depuis le dernier tick) ou l'élément est fini :
            -- le ratio lu est encore celui de l'objet sorti, on le remet à 0
            if element.quantity - exportCount ~= currentCraftQuantity or exportCount >= element.quantity then
                currentItemCompletionRatio = 0
            end

            -- Calcul de la quantité restante pour l'élément actuel
            currentCraftQuantity = element.quantity - exportCount
            -- Quantité restante au total
            quantityRestanteTotal = totalQuantity - totalExportCount - exportCount


            if totalQuantity > 0 then --Evite la division par 0
                -- Calcul de la progression globale en pourcentage
                progressRatio = ((totalQuantity - quantityRestanteTotal + currentItemCompletionRatio) / totalQuantity) * 100
            else
                progressRatio = 0
            end
            --Vérification des ressources manquantes
            ressourceMissingInfo = checkResourceAvailability()
            if ressourceMissingInfo.isMissingRessource then
                return state.empty
            end

            -- Vérification de fin de fabrication
            if currentCraftQuantity <= 0 then

                totalExportCount = totalExportCount + exportCount

                currentCraftIndex = currentCraftIndex + 1
                isCrafting = false
            end

            system.safe.writeId(displayId.progress, LT.Setting, progressRatio / 100, "Display progress " .. printerName)
            if progressRatio >= 75 then
                system.safe.writeId(displayId.progress, LT.Color, 2, "Display progress " .. printerName)
            elseif progressRatio >= 50 then
                system.safe.writeId(displayId.progress, LT.Color, 5, "Display progress " .. printerName)
            elseif progressRatio >= 25 then
                system.safe.writeId(displayId.progress, LT.Color, 3, "Display progress " .. printerName)
            else
                system.safe.writeId(displayId.progress, LT.Color, 4, "Display progress " .. printerName)
            end
            ic.net.publish("printer" .. printerName .. "/event/progress_ratio", progressRatio, {
                retain = true,
                ttl = 20,
            })
            system.safe.writeId(displayId.quantity, LT.Setting, quantityRestanteTotal, "Display quantity " .. printerName)
            ic.net.publish("printer" .. printerName .. "/event/quantity_restante", quantityRestanteTotal, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
        end,
    },
    [state.done] = {
        enter = function ()
            system.safe.writeId(displayId.state, LT.Setting, pack_ascii6(state.done), "Display state " .. printerName)
            system.safe.writeId(displayId.state, LT.Color, 3, "Display state " .. printerName)
            yield()
            system.safe.writeId(stackerId, LT.Activate, 1, "Stacker " .. printerName)

            ic.net.publish("printer" .. printerName .. "/event/state_changed", currentState, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
        end,

        tick = function ()
            sleep(4)
            system.safe.writeId(displayId.progress, LT.Setting, 0, "Display progress " .. printerName)
            system.safe.writeId(displayId.progress, LT.Color, 4, "Display progress " .. printerName)
            ic.net.publish("printer" .. printerName .. "/event/progress_ratio", 0, {
                retain = true,
                ttl = 20,
            })
            system.safe.writeId(displayId.quantity, LT.Setting, 0, "Display quantity " .. printerName)
            ic.net.publish("printer" .. printerName .. "/event/quantity_restante", 0, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
            return state.stop
        end,
    },
    [state.empty] = {
        enter = function ()
            system.safe.writeId(displayId.state, LT.Setting, pack_ascii6(state.empty), "Display state " .. printerName)
            system.safe.writeId(displayId.state, LT.Color, 6, "Display state " .. printerName)

            ic.net.publish("printer" .. printerName .. "/event/state_changed", currentState, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
        end,

        tick = function ()
            local bpStopIsActivate = system.utils.toBolean(system.safe.readId(bpStop, LT.Activate, "BP Stop " .. printerName))
            if bpStopIsActivate then
                system.safe.writeId(bpStop, LT.Open, 0, "Button stop " .. printerName)
                return state.stop
            end

            ressourceMissingInfo = checkResourceAvailability()
            if not ressourceMissingInfo.isMissingRessource then
                repriseEmpty = true
                return state.run
            end

            if isDebugMode then
                print(system.log.time() .. "h " .. system.log.level("info") .. " : isMissingRessource = " .. system.utils.color("Yellow", tostring(ressourceMissingInfo.isMissingRessource)))
                print(system.log.time() .. "h " .. system.log.level("info") .. " : missingHash = " .. system.utils.color("Red", tostring(ressourceMissingInfo.missingHash)))
                print(system.log.time() .. "h " .. system.log.level("info") .. " : missingQuantity = " .. system.utils.color("Green", tostring(ressourceMissingInfo.missingQuantity)))
            end
        end,
    },
    [state.usedManualy] = {
        enter = function ()
            ic.net.publish("printer" .. printerName .. "/event/state_changed", currentState, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
            ic.net.publish("printer" .. printerName .. "/event/manual_usage_changed", true, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
        end,
        tick = function ()
            local isPrinterUsedManualy = system.utils.toBolean(system.safe.readId(printerId, LT.Activate, printerName))
            if not isPrinterUsedManualy then
                return state.stop
            end
        end,
        exit = function ()
            ic.net.publish("printer" .. printerName .. "/event/manual_usage_changed", false, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
        end
    }
}

--Permet de changer la state machine d'étape
local function transition(newState)

    --Test si l'étape n'existe pas
    if not stateMachine[newState] then
        print("ERREUR : état inexistant : " .. tostring(newState))
        return
    end


    -- EXIT de l'ancien état
    if stateMachine[currentState].exit then --Test si la fonction exit existe si elle l'execute
        stateMachine[currentState].exit()
    end

    -- Changement d'état
    currentState = newState
    nextState = nil

    -- ENTER du nouvel état
    if stateMachine[currentState].enter then
        stateMachine[currentState].enter()
    end

    if isDebugMode then
        print(system.log.time() .. "h " .. system.log.level("debug") .. " : New State --> " .. system.utils.color("Yellow", newState))
    end
end

----------------------------
-- Définition des functions
----------------------------

--Test si des ressources son manquantes dans l'imprimante
checkResourceAvailability = function()
    local rawData = mem_get_id(printerId, 54)

    if rawData ~= nil and rawData ~= 0 then
        --Extraction de l'op_code  bit 0-7
        local opCode = bit_and(rawData, 255)

        if opCode == 9 then
            --Extraction de la quantité manquantes bit 8-15
            local missingQuantity = bit_and(bit_srl(rawData, 8), 255)

            --Extraction du reagent_hash bit 16-47
            local hashUnsigned = bit_and(bit_sra(rawData, 16), 4294967295)
            -- Conversion UInt32 -> Int32 (complément à 2)
            local missingReagent = hashUnsigned
            if missingReagent >= 2147483648 then
                missingReagent = missingReagent - 4294967296
            end

            local missingHash = reagentToPrefab[missingReagent]
            if missingHash ~= nil and missingHash ~= 0 then
                return {
                    isMissingRessource = true,
                    missingHash = missingHash,
                    missingQuantity = missingQuantity,
                }
            else
                return {
                    isMissingRessource = false,
                    missingHash = missingHash,
                    missingQuantity = missingQuantity,
                }
            end
        else
            print(system.log.time() .. "h " .. system.log.level("fatal") .. " : OP_CODE reçue " .. tostring(opCode) .. " Valeur attendu : 9")
            error("OP_CODE reçue " .. tostring(opCode) .. " Valeur attendu : 9")
        end
    end
    return {
        isMissingRessource = false,
        missingHash = nil,
        missingQuantity = 0,
    }
end


----------------------------
-- Définition des functions réseaux
----------------------------

local function add(fromId, fromName, payload)
    local recipeHash = system.safe.readId(printerId, LT.RecipeHash, "Printer " .. printerName)
    local recipeHashName = prefab_name(recipeHash)
    local quantity = system.safe.readId(logicNumPadId, LT.Setting, "Logic Num Pad Enter quantity " .. printerName)
    --Permet de plafoné la quantity à 255
    quantity = math.min(quantity, 255)

    if quantity > 0 then
        table.insert(listElementCraft, { recipeHashName = recipeHashName, quantity = quantity, recipeHash = recipeHash })

        totalQuantity = 0
        for index, value in ipairs(listElementCraft) do --Calcule de la quantité total d'objet dans la liste
            totalQuantity = value.quantity + totalQuantity
        end

        ic.net.publish("printer" .. printerName .. "/event/element_added", { recipeHash = recipeHashName, quantity = quantity }, {
            retain = false, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
            ttl = 0, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
        })
        ic.net.publish("printer" .. printerName .. "/event/element_total_quantity", totalQuantity, {
            retain = false, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
            ttl = 0, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
        })
    else
        print(system.log.time() .. "h " .. system.log.level("warn") ..
            " : Quantité saisie invalide ("..
            system.utils.color("Red", tostring(quantity)) ..
            ")! Valeur attendu : " ..
            system.utils.color("Yellow", "quantity > 0")
        )
    end
end
ic.net.listen("printer" .. printerName .. "/request/add", add)
local function remove(fromId, fromName, payload)
    if #listElementCraft <=0 then
        return
    end

    table.remove(listElementCraft)

    totalQuantity = 0
    for index, value in ipairs(listElementCraft) do --Calcule de la quantité total d'objet dans la liste
        totalQuantity = value.quantity + totalQuantity
    end
    ic.net.publish("printer" .. printerName .. "/event/element_removed", true, {
        retain = false, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
        ttl = 0, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
    })
    ic.net.publish("printer" .. printerName .. "/event/element_total_quantity", totalQuantity, {
        retain = false, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
        ttl = 0, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
    })
end
ic.net.listen("printer" .. printerName .. "/request/remove", remove)
local function start(fromId, fromName, payload)
    if isDebugMode then
        print(system.log.time() .. "h " .. system.log.level("debug") .. " : requete start reçue")
    end

    nextState = state.run
    transition(nextState)
end
ic.net.listen("printer" .. printerName .. "/request/start", start)
local function stop(fromId, fromName, payload)
    if isDebugMode then
        print(system.log.time() .. "h " .. system.log.level("debug") .. " : requete stop reçue")
    end

    nextState = state.stop
    transition(nextState)
end
ic.net.listen("printer" .. printerName .. "/request/stop", stop)

----------------------------
-- Init du système
----------------------------

system.safe.writeId(displayId.state, LT.Mode, 10, "Display state " .. printerName)
system.safe.writeId(displayId.progress, LT.Mode, 1, "Display progress " .. printerName)
system.safe.writeId(bpStop, LT.Color, 4, "Button stop " .. printerName)
--Execute une première fois la fonction enter de l'étape initial
if stateMachine[currentState].enter then
    stateMachine[currentState].enter()
else
    print(system.log.time() .. "h " .. system.log.level("warn") .. " : la fonction " ..
        system.utils.color("Yellow", "enter") ..
        "de la state" ..
        currentState ..
        "n'existe pas !"
    )
end
ic.net.publish("printer" .. printerName .. "/event/restart", true, {
    retain = false, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
    ttl = 0, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
})

while true do

    --Permet d'executer la fonction tick de l'état actuel a chaque tick du jeux
    if stateMachine[currentState].tick then
        nextState = stateMachine[currentState].tick()
    end

    --En Lua, une condition est fausse uniquement si la valeur est nil ou false par consequent nextConduite est un string donc elle ne vaut pas nil donc la condition est vrai
    if nextState ~= nil then
        transition(nextState)
    end

    yield()
end
