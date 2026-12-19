-- Stubbed WoW API self-check, run from the repo root: lua5.1 test.lua
local handler
local outlineOf = {}   -- [button] = outline frame created on it
local function newFrame()
    local f = { shown = false, level = 0 }
    function f:SetAllPoints() end function f:SetFrameLevel(l) self.level = l end
    function f:GetFrameLevel() return self.level end
    function f:CreateTexture() local t = {} function t:SetColorTexture() end function t:SetPoint() end
        function t:SetWidth() end function t:SetHeight() end return t end
    function f:Show() self.shown = true end function f:Hide() self.shown = false end
    function f:RegisterEvent() end function f:RegisterUnitEvent() end
    function f:SetScript(_, fn) handler = fn end
    return f
end
CreateFrame = function(_, _, parent) local f = newFrame(); if parent then outlineOf[parent] = f end; return f end
issecretvalue = function(v) return type(v) == "table" and v.secret == true end
SlashCmdList = {}
local names = { [1] = "Heal", [2] = "Flash Heal", [3] = "Power Word: Shield", [4] = "Renew" }
C_Spell = { GetSpellName = function(id) return names[id] end }
-- slot 4: a macro that resolves to a spell reports the spell ID with subtype "spell"
local slots = { { "spell", 1 }, { "macro", 9 }, { "spell", 3 }, { "macro", 4, "spell" } }
GetActionInfo = function(s) return unpack(slots[s]) end
GetMacroSpell = function() return 2 end
for i = 1, 4 do
    local b = newFrame(); b.slot = i
    function b:GetAttribute() return self.slot end
    _G["EABButton" .. i] = b
end
names[50] = "Litany of Light"
local rank = 0
C_SpecializationInfo = { GetActiveSpecGroup = function() return 1 end,
                         GetCombatConfigIDForSpecGroup = function() return 7 end }
C_ClassTalents = {}
C_Traits = {
    GetConfigInfo = function() return { treeIDs = { 1 } } end,
    GetTreeNodes = function() return { 10, 11 } end,
    GetNodeInfo = function(_, node) return { activeRank = node == 11 and rank or 1, activeEntry = { entryID = node } } end,
    GetEntryInfo = function(_, e) return { definitionID = e } end,
    GetDefinitionInfo = function(d) return { spellID = d == 11 and 50 or 3 } end,
}
dofile("LitanyMarker.lua")

local function lit()
    local s = ""
    for i = 1, 4 do local o = outlineOf[_G["EABButton" .. i]]; s = s .. ((o and o.shown) and "x" or ".") end
    return s
end
local function cast(id) handler(nil, "UNIT_SPELLCAST_SUCCEEDED", "player", "guid", id) end

handler(nil, "PLAYER_ENTERING_WORLD")
cast(1);                 assert(lit() == "....", lit())  -- no Litany (e.g. Shadow): nothing marked
rank = 1; handler(nil, "TRAIT_CONFIG_UPDATED", 7)
                         assert(lit() == "x...", lit())  -- learning it shows the Heal already cast
cast(1);                 assert(lit() == "x...", lit())  -- Heal marks button 1
cast(3);                 assert(lit() == "x...", lit())  -- a shield is not a heal: mark stays
cast({ secret = true }); assert(lit() == "x...", lit())  -- secret spell id: ignored
cast(2);                 assert(lit() == ".x..", lit())  -- Flash Heal, found through a macro
handler(nil, "ACTIONBAR_SLOT_CHANGED")
                         assert(lit() == ".x..", lit())  -- bar changes keep the mark
cast(4);                 assert(lit() == "...x", lit())  -- Renew through a spell-resolving macro
rank = 0; handler(nil, "ACTIVE_TALENT_GROUP_CHANGED", 2, 1)
                         assert(lit() == "....", lit())  -- swap to a spec without it: marks cleared
print("ok")
