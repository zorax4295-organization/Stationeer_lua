

local system = require("system")

----------------------------
-- Définition des appareil
----------------------------
local sortie_0 = 0 --P1 
local sortie_1 = 1 --P2 
local sortie_2 = 2 --P3 
local sortie_3 = 3 --P1 
local sortie_4 = 4 --P2 
local sortie_5 = 5 --P3 

----------------------------
-- Définition des Données
----------------------------
local LT = ic.enums.LogicType
local bat = 100


-------------------------------
-- STATE MACHINE
-------------------------------

--Liste des differente étape
local stateName = {
    STANDBY = "STANDBY",
    PRIORITY_1 = "PRIORITY_1",
    PRIORITY_2 = "PRIORITY_2",
}

--Décrit le comportement de chaque étape
local stateAction = {
    [stateName.STANDBY] = {

        enter = function ()
            if system.utils.try(sortie_0,LT.On)then
                system.safe.write(sortie_0,LT.On,1,"sortie_0")
            end

            if system.utils.try(sortie_3,LT.On)then
                system.safe.write(sortie_3,LT.On,1,"sortie_0bis")
            end

            if system.utils.try(sortie_1,LT.On)then
                system.safe.write(sortie_1,LT.On,1,"sortie_1")
            end
            if system.utils.try(sortie_4,LT.On)then
                system.safe.write(sortie_4,LT.On,1,"sortie_1bis")
            end

            if system.utils.try(sortie_2,LT.On)then
                system.safe.write(sortie_2,LT.On,1,"sortie_2")
            end

            if system.utils.try(sortie_5,LT.On)then
                system.safe.write(sortie_4,LT.On,1,"sortie_2bis")
            end
        end,

        tick = function()
            if bat <= 60 then
                return stateName.PRIORITY_1
            elseif bat<=30 then
                return stateName.PRIORITY_2
            end

        end,
    },

    [stateName.PRIORITY_1] = {
        enter = function ()
            if system.utils.try(sortie_0,LT.On)then
                system.safe.write(sortie_0,LT.On,0,"sortie_0")
            end

            if system.utils.try(sortie_3,LT.On)then
                system.safe.write(sortie_3,LT.On,0,"sortie_0bis")
            end

            if system.utils.try(sortie_1,LT.On)then
                system.safe.write(sortie_1,LT.On,1,"sortie_1")
            end
            if system.utils.try(sortie_4,LT.On)then
                system.safe.write(sortie_4,LT.On,1,"sortie_1bis")
            end

            if system.utils.try(sortie_2,LT.On)then
                system.safe.write(sortie_2,LT.On,1,"sortie_2")
            end
            
            if system.utils.try(sortie_5,LT.On)then
                system.safe.write(sortie_4,LT.On,1,"sortie_2bis")
            end
        end,
        tick = function ()
            if bat<=30 then
                return stateName.PRIORITY_2
            elseif bat>60  then
               return stateName.STANDBY 
            end
        end,

    },

    [stateName.PRIORITY_2] = {
        enter = function ()
            if system.utils.try(sortie_0,LT.On)then
                system.safe.write(sortie_0,LT.On,0,"sortie_0")
            end

            if system.utils.try(sortie_3,LT.On)then
                system.safe.write(sortie_3,LT.On,0,"sortie_0bis")
            end

            if system.utils.try(sortie_1,LT.On)then
                system.safe.write(sortie_1,LT.On,0,"sortie_1")
            end
            if system.utils.try(sortie_4,LT.On)then
                system.safe.write(sortie_4,LT.On,0,"sortie_1bis")
            end

            if system.utils.try(sortie_2,LT.On)then
                system.safe.write(sortie_2,LT.On,1,"sortie_2")
            end
            
            if system.utils.try(sortie_5,LT.On)then
                system.safe.write(sortie_4,LT.On,1,"sortie_2bis")
            end
        end,

        tick = function ()
            if bat>30  then
               return stateName.STANDBY 
            end
        end,

    },

}



--Contient l'étape actuelle de la state machine
local currentState = stateName.STANDBY

--Permet de changer la state machine d'étape
local function transition(newState)

    --Test si l'étape n'existe pas
    if not stateAction[newState] then
        print("ERREUR : état inexistant : " .. tostring(newState))
        return
    end


    -- EXIT de l'ancien état
    if stateAction[currentState].exit then --Test si la fonction exit existe si elle l'execute
        stateAction[currentState].exit()
    end

    -- Changement d'état
    currentState = newState

    -- ENTER du nouvel état
    if stateAction[currentState].enter then
        stateAction[currentState].enter()
    end


    print(system.log.time() .. "h " .. system.log.level("debug") .. " : ÉTAT actuel : " .. system.utils.color("Yellow", newState))
end

----------------------------
-- Init du système
----------------------------

--Execute une première fois la fonction enter de l'étape initial
if stateAction[currentState].enter then
    stateAction[currentState].enter()
else
    print(system.log.time() .. "h " .. system.log.level("warn") .. " : la fonction " ..
        system.utils.color("Yellow", "enter") ..
        "de la state" ..
        currentState ..
        "n'existe pas !"
    )
end

while true do

    local nextState = stateAction[currentState].tick()

    --En Lua, une condition est fausse uniquement si la valeur est nil ou false par consequent nextConduite est un string donc elle ne vaut pas nil donc la condition est vrai
    if nextState ~= nil then
        transition(nextState)
    end

    yield()
end