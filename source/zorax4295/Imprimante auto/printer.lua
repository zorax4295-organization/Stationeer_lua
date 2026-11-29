--Rajouter le fait de tester si l'imprimante a les ressource necessaire pour crafter gerer la state EMPTY quoi


-------------------------------
-- Configuration
-------------------------------

local system = require("system")

--- Entrées

local bpStart = ic.find("Button start Autolathe")
local bpStop = ic.find("Button stop Autolathe")

--- Sortie

--Liste les different Led display
local displayId = {
    state = ic.find("Display state Autolathe"),
    quantity = ic.find("Display quantity Autolathe"),
    progress = ic.find("Display progress Autolathe")
}
--Liste tout les nom d'imprimante
local printerNameList = {
    autolathe = "Autolathe",
    electronics = "Électronics Printer",
    hydraulic = "Hydraulic Pipe Bender",
}
--Nom de l'imprimante choisie
local printerName = printerNameList.autolathe
local printerId = ic.find(printerName)
local stackerId = ic.find("Stacker Autolathe")
local logicNumPadId = ic.find("Enter quantity Autolathe")

----------------------------
-- Définition des données
----------------------------

local LT = ic.enums.LogicType
local nextState
local isDebugMode = true
--Determine si des objet son présent dans la liste des objet à craft
local objectSelected = false
--List les different état du système
local state = {
    stop = "STOP",
    run = "RUN",
    done = "DONE",
    empty = "EMPTY",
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

            ic.net.publish("printer/event/state_changed", currentState, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
            ic.net.publish("printer/event/updateActionButton", "start", {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
        end,

        tick = function ()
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

            ic.net.publish("printer/event/state_changed", currentState, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
            ic.net.publish("printer/event/updateActionButton", "stop", {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })

            quantityRestanteTotal = totalQuantity
            currentCraftIndex = 1
            currentCraftQuantity = 0
            totalExportCount = 0
            isCrafting = false
        end,

        tick = function ()
            local bpStopIsActivate = system.utils.toBolean(system.safe.readId(bpStop, LT.Activate, "BP Stop " .. printerName))
            if bpStopIsActivate then
                system.safe.writeId(bpStop, LT.Open, 0, "Button stop")
                return state.stop
            end

            -- Vérification de la liste
            local element = listElementCraft[currentCraftIndex]
            if element == nil then
                return state.done
            end

            --Initialisation d'un nouvel élément
            if not isCrafting then
                currentCraftQuantity = element.quantity

                -- Réinitialisation des compteurs de l'imprimante
                system.safe.writeId(printerId, LT.ClearMemory, 1, printerName)
                -- Sélection de la recette
                system.safe.writeId(printerId, LT.RecipeHash, element.recipeHash, printerName)
                system.safe.writeId(printerId, LT.Activate, 1, printerName)

                isCrafting = true
            end

            --Quantité d'objet sortie par l'imprimante pour l'element actuel
            local exportCount = system.safe.readId(printerId, LT.ExportCount, printerName)

            -- Calcul de la quantité restante pour l'élément actuel
            currentCraftQuantity = element.quantity - exportCount
            -- Quantité restante au total
            quantityRestanteTotal = totalQuantity - totalExportCount - exportCount

            -- Lecture de la progression de l'objet actuellement fabriqué
            local currentItemCompletionRatio = system.safe.readId(printerId, LT.CompletionRatio, printerName)

            if totalQuantity > 0 then --Evite la division par 0
                -- Calcul de la progression globale en pourcentage
                progressRatio = ((totalQuantity - quantityRestanteTotal + currentItemCompletionRatio) / totalQuantity) * 100
            else
                progressRatio = 0
            end


            -- Vérification de fin de fabrication
            if currentCraftQuantity <= 0 then

                totalExportCount = totalExportCount + exportCount

                system.safe.writeId(printerId, LT.Activate, 0, printerName)

                currentCraftIndex = currentCraftIndex + 1
                isCrafting = false
            end

            system.safe.writeId(displayId.progress, LT.Setting, progressRatio / 100, "Display progress Autolathe")
            if progressRatio >= 75 then
                system.safe.writeId(displayId.progress, LT.Color, 2, "Display progress Autolathe")
            elseif progressRatio >= 50 then
                system.safe.writeId(displayId.progress, LT.Color, 5, "Display progress Autolathe")
            elseif progressRatio >= 25 then
                system.safe.writeId(displayId.progress, LT.Color, 3, "Display progress Autolathe")
            else
                system.safe.writeId(displayId.progress, LT.Color, 4, "Display progress Autolathe")
            end
            ic.net.publish("printer/event/progress_ratio", progressRatio, {
                retain = true,
                ttl = 20,
            })
            system.safe.writeId(displayId.quantity, LT.Setting, quantityRestanteTotal, "Display quantity Autolathe")
            ic.net.publish("printer/event/quantity_restante", quantityRestanteTotal, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
        end,

        exit = function ()
            yield()
            system.safe.writeId(stackerId, LT.Activate, 1, "Stacker " .. printerName)
        end
    },
    [state.done] = {
        enter = function ()
            system.safe.writeId(displayId.state, LT.Setting, pack_ascii6(state.done), "Display state " .. printerName)
            system.safe.writeId(displayId.state, LT.Color, 3, "Display state " .. printerName)

            ic.net.publish("printer/event/state_changed", currentState, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
        end,

        tick = function ()
            sleep(4)
            system.safe.writeId(displayId.progress, LT.Setting, 0, "Display progress Autolathe")
            system.safe.writeId(displayId.progress, LT.Color, 4, "Display progress Autolathe")
            ic.net.publish("printer/event/progress_ratio", 0, {
                retain = true,
                ttl = 20,
            })
            system.safe.writeId(displayId.quantity, LT.Setting, 0)
            ic.net.publish("printer/event/quantity_restante", 0, {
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

            ic.net.publish("printer/event/state_changed", currentState, {
                retain = true, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
                ttl = 20, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
            })
        end,
    },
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


----------------------------
-- Définition des functions réseaux
----------------------------

local function add(fromId, fromName, payload)
    local recipeHash = system.safe.readId(printerId, LT.RecipeHash, "Printer" .. printerName)
    local recipeHashName = prefab_name(recipeHash)
    local quantity = system.safe.readId(logicNumPadId, LT.Setting, "Logic Num Pad Enter quantity Autolathe")
    table.insert(listElementCraft, { recipeHashName = recipeHashName, quantity = quantity, recipeHash = recipeHash })
    totalQuantity = 0
    for index, value in ipairs(listElementCraft) do --Calcule de la quantité total d'objet dans la liste
        totalQuantity = value.quantity + totalQuantity
    end

    ic.net.publish("printer/event/element_added", { recipeHash = recipeHashName, quantity = quantity }, {
        retain = false, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
        ttl = 0, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
    })
    ic.net.publish("printer/event/element_total_quantity", totalQuantity, {
        retain = false, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
        ttl = 0, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
    })
end
ic.net.listen("printer/request/add", add)
local function remove(fromId, fromName, payload)
    if #listElementCraft <=0 then
        return
    end

    table.remove(listElementCraft)

    totalQuantity = 0
    for index, value in ipairs(listElementCraft) do --Calcule de la quantité total d'objet dans la liste
        totalQuantity = value.quantity + totalQuantity
    end
    ic.net.publish("printer/event/element_removed", true, {
        retain = false, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
        ttl = 0, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
    })
    ic.net.publish("printer/event/element_total_quantity", totalQuantity, {
        retain = false, --Mémorise le dernier message publié pour ce sujet. Tout nouvel abonné recevra immédiatement cette valeur même si elle a été publiée avant son abonnement.
        ttl = 0, --Temps de conservation du message retenu, en secondes. Après expiration, le message n'est plus distribué aux nouveaux abonnés.
    })
end
ic.net.listen("printer/request/remove", remove)
local function start(fromId, fromName, payload)
    if isDebugMode then
        print(system.log.time() .. "h " .. system.log.level("debug") .. " : requete start reçue")
    end

    nextState = state.run
    transition(nextState)
end
ic.net.listen("printer/request/start", start)
local function stop(fromId, fromName, payload)
    if isDebugMode then
        print(system.log.time() .. "h " .. system.log.level("debug") .. " : requete stop reçue")
    end

    nextState = state.stop
    transition(nextState)
end
ic.net.listen("printer/request/stop", stop)

----------------------------
-- Init du système
----------------------------

system.safe.writeId(displayId.state, LT.Mode, 10, "Display state Autolathe")
system.safe.writeId(displayId.progress, LT.Mode, 1, "Display progress Autolathe")
system.safe.writeId(bpStop, LT.Color, 4, "Button stop")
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