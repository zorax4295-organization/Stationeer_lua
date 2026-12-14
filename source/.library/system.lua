--@module system

local system = {}
system.log={}
system.safe={}
system.utils={}

---@class LogicType
---@class LogicSlotType
---@class Average
---@class LogicBatchMethod


----------------------------
-- Définition des fonctions
----------------------------

--Get time
---@return string
function system.log.time()
    return "Day " .. util.days_past()-1 .. " | " .. util.clock_time("HH")
end


--Renvoie un niveau de log formater
---@overload fun(value: "info"|"warn"|"fatal"|"debug"): string
function system.log.level(value)
    if value=="info" then return "[<color=#008000>INFO</color>]"
    elseif value=="warn" then return "[<color=#FFA500>WARN</color>]"
    elseif value=="fatal" then return "[<color=#FF0000>FATAL</color>]"
    elseif value=="debug" then return "[<color=#FFFF00>DEBUG</color>]"
    else
        print(system.log.time().."h "..system.log.level("warn").." : level invalide")
        return ""
    end
end

-- Renvoie le nom de la librairie formaté
---@param name string
---@return string
function system.log.moduleName(name)
    if type(name) ~= "string" then
        print(system.log.time().."h "..system.log.level("warn").." : Le nom du module n'est pas de type string")
        return ""
    end

    return "<color=#008000><</color>Module : <color=#FFFF00>" .. name .. "</color><color=#008000>></color>"
end



--Écriture protéger d'une valeur sur un appareil avec gestion d'erreur
---@param device integer
---@param logicType LogicType
---@param value number
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.write(device, logicType, value, nameDevice)
    local status, err = pcall(function()
        ic.write(device, logicType, value)
    end)
    if status==false then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>]. Erreur : "..tostring(err))
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    end
end

--Écriture protéger d'une valeur sur un appareil avec gestion d'erreur
---@param deviceId integer
---@param logicType LogicType
---@param value number
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.writeId(deviceId, logicType, value, nameDevice)
    local status, err = pcall(function()
        ic.write_id(deviceId, logicType, value)
    end)
    if status==false then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>]. Erreur : "..tostring(err))
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    end
end

--Écriture protéger d'une valeur sur un appareil avec gestion d'erreur
---@param device integer
---@param slot integer
---@param slotType LogicSlotType
---@param value number
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.writeSlot(device, slot, slotType, value, nameDevice)
    local status, err = pcall(function()
        ic.write_slot(device, slot, slotType, value)
    end)
    if status==false then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>]. Erreur : "..tostring(err))
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    end
end

--Écriture protéger d'une valeur sur un appareil avec gestion d'erreur
---@param deviceId integer
---@param slot integer
---@param slotType LogicSlotType
---@param value number
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.writeSlotId(deviceId, slot, slotType, value, nameDevice)
    local status, err = pcall(function()
        ic.write_slot_id(deviceId, slot, slotType, value)
    end)
    if status==false then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>]. Erreur : "..tostring(err))
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    end
end






--Écriture protéger d'une valeur sur un appareil avec gestion d'erreur
---@param device integer
---@param logicType LogicType
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
---@return number
function system.safe.read(device, logicType, nameDevice)
    local value = ic.read(device, logicType)
    if value==nil then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    else
        return value
    end
end

--Écriture protéger d'une valeur sur un appareil avec gestion d'erreur
---@param deviceId integer
---@param logicType LogicType
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
---@return number
function system.safe.readId(deviceId, logicType, nameDevice)
    local value = ic.read_id(deviceId, logicType)
    if value==nil then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    else
        return value
    end
end

--Écriture protéger d'une valeur sur un appareil avec gestion d'erreur
---@param device integer
---@param slot integer
---@param slotType LogicSlotType
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
---@return number
function system.safe.readSlot(device, slot, slotType, nameDevice)
    local value = ic.read_slot(device, slot, slotType)
    if value==nil then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    else
        return value
    end
end

--Écriture protéger d'une valeur sur un appareil avec gestion d'erreur
---@param deviceId integer
---@param slot integer
---@param slotType LogicSlotType
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
---@return number
function system.safe.readSlotId(deviceId, slot, slotType, nameDevice)
    local value = ic.read_slot_id(deviceId, slot, slotType)
    if value==nil then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    else
        return value
    end
end






--Renvoie un string colorier
---@param color "Blue" | "Red" | "Orange" | "Yellow" | "Green" | "Gray" | "White" | "Black" | "Brown" | "Pink" | "Purple" | "Khaki"
---@param message string
---@return string
function system.utils.color(color, message)
    if color=="Blue" then
        return "<color=#212AA5>" .. message .. "</color>"
    elseif color == "Red" then
        return "<color=#E70200>" .. message .. "</color>"
    elseif color == "Orange" then
        return "<color=#FF662B>" .. message .. "</color>"
    elseif color == "Yellow" then
        return "<color=#FFBC1B>" .. message .. "</color>"
    elseif color == "Green" then
        return "<color=#3F9B39>" .. message .. "</color>"
    elseif color == "Gray" then
        return "<color=#7B7B7B>" .. message .. "</color>"
    elseif color == "White" then
        return "<color=#E7E7E7>" .. message .. "</color>"
    elseif color == "Black" then
        return "<color=#080908>" .. message .. "</color>"
    elseif color == "Brown" then
        return "<color=#633C2B>" .. message .. "</color>"
    elseif color == "Pink" then
        return "<color=#E41C99>" .. message .. "</color>"
    elseif color == "Purple" then
        return "<color=#732CA7>" .. message .. "</color>"
    elseif color == "Khaki" then
        return "<color=#63633F>" .. message .. "</color>"
    end
    print(system.log.time().."h "..system.log.level("warn").." : Couleur invalide")
    return message
end

--Transforme un entier 0 ou 1 en un boolean si la valeur n'est pas coorect renvoie la valeur sans transformation
---@param value integer
function system.utils.toBolean(value)
    if type(value) ~= "number" then
        print(system.log.time().."h "..system.log.level("warn").." : value n'est pas de type number")
        return value
    elseif value ~= 0 and value ~= 1 then
        print(system.log.time().."h "..system.log.level("warn").." : value doit être 0 ou 1")
        return value
    end

    if value == 1 then
        return true
    end
    return false
end

--Permet de tester si une variable vaut NaN
---@param value any
---@return boolean
function system.utils.isNaN(value)
    if value ~= value then
        return true
    end
    return false
end

--Permet de retourner le nombre a envoyer dans le LT Mode
---@param mode "Default" | "Percent" | "Power" | "Kelvin" | "Celsius" | "Meters" | "Credits" | "Seconds" | "Minutes" | "Days" | "String" | "Fahrenheit" | "Litres" | "Mol" | "Pa" | "Newtons" | "Degrees"
---@return integer 0-16
function system.utils.displayMode(mode)
    local modeList = {
        Default = 0,
        Percent = 1,
        Power = 2,
        Kelvin = 3,
        Celsius = 4,
        Meters = 5,
        Credits = 6,
        Seconds = 7,
        Minutes = 8,
        Days = 9,
        String = 10,
        Fahrenheit = 11,
        Litres = 12,
        Mol = 13,
        Pa = 14,
        Newtons = 15,
        Degrees = 16,
    }
    return modeList[mode]
end

--Condition pour tester si une valeur se trouve plus ou moin dans une plage absolut
---@param min number
---@param max number
---@param value number | NaN
function system.utils.inRangeAbsolute(min, max, value)
    if type(min) ~= "number" then
        print(system.log.time().."h "..system.log.level("warn").." : relativeMin n'est pas de type number")
        return false
    elseif type(max) ~= "number" then
        print(system.log.time().."h "..system.log.level("warn").." : relativeMax n'est pas de type number")
        return false
    elseif type(value) ~= "number" then
        print(system.log.time().."h "..system.log.level("warn").." : value n'est pas de type number")
        return false
    end

    if value >= min and value <= max then
        return true
    end

    return false
end

--Condition pour tester si une valeur se trouve plus ou moin dans une plage par rapport a une cible
---@param target number
---@param margin number
---@param value number | NaN
function system.utils.inRangeMarge(target, margin, value)
    if type(target) ~= "number" then
        print(system.log.time().."h "..system.log.level("warn").." : target n'est pas de type number")
        return false
    elseif type(margin) ~= "number" then
        print(system.log.time().."h "..system.log.level("warn").." : margin n'est pas de type number")
        return false
    elseif type(value) ~= "number" then
        print(system.log.time().."h "..system.log.level("warn").." : value n'est pas de type number")
        return false
    end

    if value >= target - margin and value <= target + margin then
        return true
    end

    return false
end

--Fonction pour tester si une valeur se trouve plus ou moin dans une plage d'angle par rapport a une cible
---@param target number
---@param margin number
---@param value number | NaN
function system.utils.inRangeAngle(target, margin, value)
    if type(target) ~= "number" then
        print(system.log.time().."h "..system.log.level("warn").." : target n'est pas de type number")
        return false
    elseif type(margin) ~= "number" then
        print(system.log.time().."h "..system.log.level("warn").." : margin n'est pas de type number")
        return false
    elseif type(value) ~= "number" or value ~= value then
        print(system.log.time().."h "..system.log.level("warn").." : value n'est pas de type number ou vaut NaN")
        return false
    end

    target = target % 360
    value = value % 360

    local diff = math.abs(value - target)

    if diff <= margin or diff >= 360 - margin then
        return true
    end

    return false
end

--Fonction pour tester si l'appareil existe
---@param Device integer
---@param LogicType LogicType
---@return boolean
function system.utils.try (Device,LogicType)
    local reponse = ic.read(Device,LogicType)
    if reponse == nil then
        return false
    end
    return true
end




--Écriture protéger d'une valeur sur des appareils avec gestion d'erreur <p>
--La méthode sert a definir quelle valeur pour le retour est prise en compte la Max Min ect
---@param hash integer
---@param logicType LogicType
---@param value number
---@param methode LogicBatchMethod -- definie quelle valeur pour le retour est prise en compte
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.batch_write(hash, logicType, value, methode, nameDevice)
    ic.batch_write(hash, logicType, value)
    yield()
    local actualValue = ic.batch_read(hash, logicType, methode)
    if actualValue ~= value then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    end
end

--Écriture protéger d'une valeur sur des appareils avec gestion d'erreur
---@param hash integer
---@param nameHash integer
---@param logicType LogicType
---@param value number
---@param methode LogicBatchMethod -- definie quelle valeur pour le retour est prise en compte
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.batch_write_name(hash, nameHash, logicType, value, methode, nameDevice)
    ic.batch_write_name(hash, nameHash, logicType, value)
    yield()
    local actualValue = ic.batch_read_name(hash, nameHash, logicType, methode)
    if actualValue ~= value then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    end
end

--Écriture protéger d'une valeur sur des appareils avec gestion d'erreur
---@param hash integer
---@param slot integer
---@param slotType LogicSlotType
---@param value number
---@param methode LogicBatchMethod -- definie quelle valeur pour le retour est prise en compte
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.batch_write_slot(hash, slot, slotType, value, methode, nameDevice)
    ic.batch_write_slot(hash, slot, slotType, value)
    yield()
    local actualValue = ic.batch_read_slot(hash, slot, slotType, methode)
    if actualValue ~= value then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    end
end

--Écriture protéger d'une valeur sur des appareils avec gestion d'erreur
---@param hash integer
---@param nameHash integer
---@param slot integer
---@param slotType LogicSlotType
---@param value number
---@param methode LogicBatchMethod -- definie quelle valeur pour le retour est prise en compte
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.batch_write_slot_name(hash, nameHash, slot, slotType, value, methode, nameDevice)
    ic.batch_write_slot_name(hash, nameHash, slot, slotType, value)
    yield()
    local actualValue = ic.batch_read_slot_name(hash, nameHash, slot, slotType, methode)
    if actualValue ~= value then
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    end
end






--Écriture protéger d'une valeur sur des appareils avec gestion d'erreur <p>
--La méthode sert a definir quelle valeur pour le retour est prise en compte la Max Min ect
---@param hash integer
---@param logicType LogicType
---@param methode LogicBatchMethod -- definie quelle méthode de lecture
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.batch_read(hash, logicType, methode, nameDevice)
    local value = ic.batch_read(hash, logicType, methode)
    if value == nil or value ~= value then -- value ~= value parceque si value = NaN alors la particularité est que tous les nombres sont égaux à eux-mêmes Sauf NaN
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    else
        return value
    end
end

--Écriture protéger d'une valeur sur des appareils avec gestion d'erreur <p>
--La méthode sert a definir quelle valeur pour le retour est prise en compte la Max Min ect
---@param hash integer
---@param nameHash integer
---@param logicType LogicType
---@param methode LogicBatchMethod -- definie quelle méthode de lecture
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.batch_read_name(hash, nameHash, logicType, methode, nameDevice)
    local value = ic.batch_read_name(hash, nameHash, logicType, methode)
    if value == nil or value ~= value then -- value ~= value parceque si value = NaN alors la particularité est que tous les nombres sont égaux à eux-mêmes Sauf NaN
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    else
        return value
    end
end

--Écriture protéger d'une valeur sur des appareils avec gestion d'erreur <p>
--La méthode sert a definir quelle valeur pour le retour est prise en compte la Max Min ect
---@param hash integer
---@param slot integer
---@param slotType LogicSlotType
---@param methode LogicBatchMethod -- definie quelle méthode de lecture
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.batch_read_slot(hash, slot, slotType, methode, nameDevice)
    local value = ic.batch_read_slot(hash, slot, slotType, methode)
    if value == nil or value ~= value then -- value ~= value parceque si value = NaN alors la particularité est que tous les nombres sont égaux à eux-mêmes Sauf NaN
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    else
        return value
    end
end

--Écriture protéger d'une valeur sur des appareils avec gestion d'erreur <p>
--La méthode sert a definir quelle valeur pour le retour est prise en compte la Max Min ect
---@param hash integer
---@param nameHash integer
---@param slot integer
---@param slotType LogicSlotType
---@param methode LogicBatchMethod -- definie quelle méthode de lecture
---@param nameDevice string|nil -- nom de l'appareil renvoyer dans les log en cas d'erreur
function system.safe.batch_read_slot_name(hash, nameHash, slot, slotType, methode, nameDevice)
    local value = ic.batch_read_slot_name(hash, nameHash, slot, slotType, methode)
    if value == nil or value ~= value then -- value ~= value parceque si value = NaN alors la particularité est que tous les nombres sont égaux à eux-mêmes Sauf NaN
        print(system.log.time().."h "..system.log.level("fatal").." : Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].")
        error("Device manquant : [<color=#FFFF00>"..(nameDevice==nil and "Unknow" or nameDevice).."</color>].") -- Permet de faire crash et de renvoyer l'erreur
    else
        return value
    end
end

return system -- equivalent a un export en java
