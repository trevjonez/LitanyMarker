-- LitanyMarker: outline every action button holding the heal you cast last.
-- Litany of Light refunds mana when a heal differs from the previous one, so
-- the outlined button is the one NOT to press next.

-- shortcut: English names, guessed from the talent text ("a healing spell"); prune or add
-- by watching the mana refund in game. Ranks share a name, so all ranks count as one spell
-- (verified in game 2026-12-09: no refund going from a low rank to the max rank).
local HEALS = {
    ["Lesser Heal"] = true, ["Heal"] = true, ["Greater Heal"] = true,
    ["Flash Heal"] = true, ["Renew"] = true, ["Prayer of Healing"] = true,
    ["Binding Heal"] = true, ["Prayer of Mending"] = true,
}

-- Blizzard bars plus EllesmereUI's own buttons (EABButton<n>).
local BARS = {
    EABButton = 180, ActionButton = 12, MultiBarBottomLeftButton = 12,
    MultiBarBottomRightButton = 12, MultiBarRightButton = 12, MultiBarLeftButton = 12,
    MultiBar5Button = 12, MultiBar6Button = 12, MultiBar7Button = 12,
}

local TALENT = "Litany of Light"
local talented      -- does the active spec have TALENT? nothing is marked without it
local last          -- name of the last heal cast
local marks = {}    -- [button] = outline frame

local function plain(v) return v ~= nil and not issecretvalue(v) end

local function buttonSpellName(btn)
    local slot = btn:GetAttribute("action")
    if not plain(slot) then slot = btn.action end -- Blizzard buttons may only carry .action
    if not plain(slot) then return end
    local kind, id, sub = GetActionInfo(slot)
    -- A macro that resolves to a spell already reports that spell's ID (subtype "spell", seen on
    -- Forever 1.60.1); only other macros report the macro index.
    if kind == "macro" and sub ~= "spell" then id = GetMacroSpell(id) elseif kind ~= "spell" and kind ~= "macro" then return end
    if not plain(id) then return end
    local name = C_Spell.GetSpellName(id)
    if plain(name) then return name end
end

local function outline(btn)
    local f = marks[btn]
    if f then return f end
    -- Plain (non-secure) child frame: showing/hiding it is fine in combat.
    f = CreateFrame("Frame", nil, btn)
    f:SetAllPoints()
    f:SetFrameLevel(btn:GetFrameLevel() + 10)
    local t = 2
    for _, p in ipairs({ { "TOPLEFT", "TOPRIGHT", nil, t }, { "BOTTOMLEFT", "BOTTOMRIGHT", nil, t },
                         { "TOPLEFT", "BOTTOMLEFT", t, nil }, { "TOPRIGHT", "BOTTOMRIGHT", t, nil } }) do
        local e = f:CreateTexture(nil, "OVERLAY")
        e:SetColorTexture(1, 0.82, 0, 1)
        e:SetPoint(p[1]); e:SetPoint(p[2])
        if p[3] then e:SetWidth(p[3]) else e:SetHeight(p[4]) end
    end
    marks[btn] = f
    return f
end

-- Walk the active talent config for TALENT at rank >= 1. Forever's talent frame takes the
-- config from the active spec group (camelot/classtalents); retail's call is the fallback.
local function hasTalent()
    local S, T = C_SpecializationInfo, C_Traits
    local cfg = S.GetCombatConfigIDForSpecGroup and S.GetCombatConfigIDForSpecGroup(S.GetActiveSpecGroup())
        or C_ClassTalents.GetActiveConfigID()
    local info = cfg and T.GetConfigInfo(cfg)
    for _, tree in ipairs(info and info.treeIDs or {}) do
        for _, node in ipairs(T.GetTreeNodes(tree) or {}) do
            local n = T.GetNodeInfo(cfg, node)
            local entry = n and n.activeRank > 0 and n.activeEntry and T.GetEntryInfo(cfg, n.activeEntry.entryID)
            local def = entry and entry.definitionID and T.GetDefinitionInfo(entry.definitionID)
            if def and def.spellID and C_Spell.GetSpellName(def.spellID) == TALENT then return true end
        end
    end
    return false
end

local function refresh()
    for prefix, n in pairs(BARS) do
        for i = 1, n do
            local btn = _G[prefix .. i]
            if btn and btn.GetAttribute then
                local hit = talented and last and buttonSpellName(btn) == last
                if hit then outline(btn):Show() elseif marks[btn] then marks[btn]:Hide() end
            end
        end
    end
end

local ev = CreateFrame("Frame")
ev:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ACTIONBAR_SLOT_CHANGED", "ACTIONBAR_PAGE_CHANGED",
                     "UPDATE_BONUS_ACTIONBAR", "UPDATE_MACROS",
                     "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED" }) do
    ev:RegisterEvent(e)
end
local TALENT_EVENTS = { PLAYER_ENTERING_WORLD = true, TRAIT_CONFIG_UPDATED = true,
                        PLAYER_TALENT_UPDATE = true, ACTIVE_TALENT_GROUP_CHANGED = true }
ev:SetScript("OnEvent", function(_, event, _, _, spellID)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        -- Secret while spell casts are restricted: keep the old mark rather than guess.
        if not plain(spellID) then return end
        local name = C_Spell.GetSpellName(spellID)
        if not (plain(name) and HEALS[name]) or name == last then return end
        last = name
    elseif TALENT_EVENTS[event] then
        talented = hasTalent()
    end
    refresh()
end)

SLASH_LITANYMARKER1 = "/litany"
SlashCmdList.LITANYMARKER = function() print("LitanyMarker: " .. TALENT .. " learned = " .. tostring(talented) .. ", last heal = " .. tostring(last)) end
