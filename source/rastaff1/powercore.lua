local system = require("system")

----------------------------
-- Définition des appareil
----------------------------
local bat = ic.batch_read_name
----------------------------
-- Définition des Données
----------------------------
local LT = ic.enums.LogicType
local ratioBat = 0
local powerReq = 0
local powerAvalable = 0
local powerAv = 0
