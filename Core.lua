-- Full Health Forever - core: settings, events, the update tick, commands.

local _, ns = ...
local L = ns.L
local E = ns.Engine
local H = ns.HUD

ns.VERSION = "0.1.7"
-- the commit a zip was built from: git fills it in when it packs the zip (export-subst)
local build = "$Format:%h$"
ns.BUILD = build:find("^%$") == nil and build ~= "" and build or nil
function ns.VersionText() return ns.BUILD and (ns.VERSION .. " (" .. ns.BUILD .. ")") or ns.VERSION end
ns.BUG_URL = "https://github.com/KesaObscura/FullHealthForever/issues"

-- profile defaults
ns.DEFAULTS = {
  role = "auto",
  thrAggro = 0.35, thrNoAggro = 0.25, thrTank = 0.30,
  groups = { stone = true, potion = true, bandage = true, defensive = true },
  calmIcons = false,      -- as the series: an icon shows only when it lights up
  barMarks = "all",       -- marks of the lines on the bar: all / main (the one in use) / none
  shadowSec = 2,          -- the shadow: health this many seconds ago; 0 = off
  healthText = "value",   -- as the mana numbers: "2932 / 3731" / "percent" / "both" / "off"
  barColor = "green",
  fadeAlpha = 1,          -- the bar and its text out of combat (1: no fading)
  fadeFull = true,        -- fade only while the health is full: back as soon as health is lost
  fadeCombat = false,     -- with fadeFull: also in combat
  cdShow = 5,             -- in danger an icon already shows this many seconds before it is ready
                          -- (grey, counting down); 0: off
  textScale = 1,          -- size of the health text
  threatIcon = true,
  onlyCombat = false,     -- as the series: the bar shows out of combat too
  showSolo = true, showParty = true, showRaid = true,
  iconSize = 48, iconGap = 6,
  barLength = 0,          -- 0 = auto: room for every icon that can appear (at least 3)
  barThickness = 16,
  barPosition = "below",  -- "below" / "above" the icons
  barBorder = true,       -- the dark outline and shadow around the bar
  onTop = false,          -- drawn above other addons' frames
  scale = 1,              -- the whole frame (/fhf scale)
  showNews = true,        -- a short "what's new" window after an update
  locked = true,
  point = false, -- false: the default place
}
-- sizes that "Reset size" puts back
local SIZE_KEYS = { "iconSize", "iconGap", "barLength", "barThickness", "textScale", "scale" }
ns.GROUPS = { "stone", "potion", "bandage", "defensive" }
local ACCOUNT_DEFAULTS = { language = "auto", dbVersion = 1 }

local acct, db
ns.state = { hold = false, holdArmed = false, bandagedUntil = nil, inCombat = false }
local st = ns.state

-- chat lines start with the short name in the addon's colour (as the series: "FMF: ")
local PREFIX = "|cffe0333dFHF|r: "
function ns.Print(fmt, ...)
  local text = fmt
  if select("#", ...) > 0 then
    local ok, t = pcall(string.format, fmt, ...)
    text = ok and t or tostring(fmt)
  end
  print(PREFIX .. tostring(text))
end

local function DeepCopy(t)
  if type(t) ~= "table" then return t end
  local c = {}
  for k, v in pairs(t) do c[k] = DeepCopy(v) end
  return c
end

-- missing keys from the defaults; a value of the wrong type is replaced (a damaged file)
local function CopyDefaults(dst, src)
  for k, v in pairs(src) do
    if dst[k] == nil or (type(v) ~= type(dst[k]) and not (v == false and type(dst[k]) == "table")) then
      dst[k] = DeepCopy(v)
    elseif type(v) == "table" and type(dst[k]) == "table" then
      CopyDefaults(dst[k], v)
    end
  end
end
ns.CopyDefaults = CopyDefaults

function ns.DB() return db end
function ns.Acct() return acct end

-- the profile in use (after login and after every profile change)
-- settings of 0.1.0-0.1.3: the shadow switch, the bar width and height
local function Migrate(t)
  if t.shadow == false then t.shadowSec = 0 end
  if type(t.barWidth) == "number" and t.barWidth ~= 200 and t.barLength == nil then t.barLength = t.barWidth end
  if type(t.barHeight) == "number" and t.barThickness == nil then t.barThickness = t.barHeight end
  t.shadow, t.barWidth, t.barHeight = nil, nil, nil
  -- 0.1.4 (the series' look): the old default sizes and "only in combat" move to the new ones
  if t.dbv == nil and next(t) ~= nil then
    if t.iconSize == 40 then t.iconSize = 48 end
    if t.onlyCombat == true then t.onlyCombat = false end
  end
  -- 0.1.6: icons as the series' (only when they light up); dimmed ready icons are a choice
  if t.dbv == 2 then t.calmIcons = false end
  -- the health numbers as the mana numbers (the default was the percentage)
  if (t.dbv == 2 or t.dbv == 3) and t.healthText == "percent" then t.healthText = "value" end
  t.dbv = 4
end

function ns.ApplyProfile()
  -- a running self-test puts its settings back into the profile it started in first
  if ns.SelfTest then ns.SelfTest("stop") end
  db = ns.Profiles.ActiveTable()
  Migrate(db)
  CopyDefaults(db, ns.DEFAULTS)
  -- a profile picked during a fight never unlocks the frame (unlocked shows every icon lit)
  if not db.locked and InCombatLockdown and InCombatLockdown() then db.locked = true end
  ns.Relayout()
  ns.ApplyPosition()
  H.SetUnlocked(not db.locked)
  if ns.OnProfileChanged then ns.OnProfileChanged() end
end

-- the icons --------------------------------------------------------------------------------

local function PlayerClass()
  local ok, _, class = pcall(UnitClass, "player")
  if ok and type(class) == "string" and not E.IsSecret(class) then return class end
end

local function Usable(id)
  local ok, usable = pcall(C_Item and C_Item.IsUsableItem or IsUsableItem, id)
  if not ok or E.IsSecret(usable) then return true end
  return usable ~= false
end

-- the level an item needs (0 = none); nil while the game has not loaded the item yet
local reqLevel, reqAsked = {}, {}
function ns.RequiredLevel(id)
  local v = reqLevel[id]
  if v ~= nil then return v end
  local info = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  if not info then reqLevel[id] = 0 return 0 end
  local ok, name, _, _, _, minLevel = pcall(info, id)
  if ok and name and type(minLevel) == "number" and not E.IsSecret(minLevel) then
    reqLevel[id] = minLevel
    return minLevel
  end
  if not reqAsked[id] and C_Item and C_Item.RequestLoadItemDataByID then
    reqAsked[id] = true
    pcall(C_Item.RequestLoadItemDataByID, id)
  end
end
function ns.ResetLevels() reqLevel, reqAsked = {}, {} end -- for the tests

-- a potion or healthstone above the character's level is skipped (the next one down is shown)
local function LevelOk(id)
  local ok, lvl = pcall(UnitLevel, "player")
  if not ok or type(lvl) ~= "number" or E.IsSecret(lvl) or lvl <= 0 then return true end
  local need = ns.RequiredLevel(id)
  return not (need and need > lvl)
end
local function BandageOk(id) return LevelOk(id) and Usable(id) end

-- order by role (healer: potion last; tank: own defensives first); bandage always last
local ORDER = {
  tank = { "defensive", "stone", "potion", "bandage" },
  healer = { "stone", "defensive", "potion", "bandage" },
  dps = { "stone", "potion", "defensive", "bandage" },
}

function ns.Entries(role)
  local out = {}
  local class = PlayerClass()
  for _, g in ipairs(ORDER[role] or ORDER.dps) do
    if db.groups[g] then
      if g == "stone" or g == "potion" or g == "bandage" then
        local list = (g == "stone" and ns.STONES) or (g == "potion" and ns.POTIONS) or ns.BANDAGES
        local id = E.Strongest(list, g == "bandage" and BandageOk or LevelOk)
        if id then
          out[#out + 1] = { kind = "item", id = id, group = g }
        elseif not db.locked then
          out[#out + 1] = { kind = "placeholder", group = g } -- unlocked: show where it will be
        end
      else
        local book = E.BookByName()
        local list = {}
        for _, id in ipairs(class and ns.DEFENSIVES[class] or {}) do list[#list + 1] = id end
        for _, id in ipairs(ns.RACIAL_DEFENSIVES) do list[#list + 1] = id end
        for _, id in ipairs(list) do
          local name = E.SpellName(id)
          local skip = role == "tank" and ns.TANK_SKIP[id]
          if name and book[name] and not skip then
            out[#out + 1] = { kind = "spell", id = book[name], name = name, group = g }
          end
        end
      end
    end
  end
  return out
end

-- icons that can appear: one per item group switched on, one per own defensive (bags and
-- lit icons never change it, so the bar stays still)
function ns.IconSlots()
  local n = 0
  for _, g in ipairs(ns.GROUPS) do
    if db.groups[g] and g ~= "defensive" then n = n + 1 end
  end
  for _, e in ipairs(st.entries or {}) do
    if e.kind == "spell" then n = n + 1 end
  end
  return n
end

function ns.Relayout()
  if not db then return end
  local ok = pcall(function()
    st.role = E.Role(db.role)
    st.roleNone = db.role == "auto" and E.NoGroupRole() or false
    if st.roleNone and not st.roleHintShown then
      st.roleHintShown = true -- once per session
      ns.Print(L.roleNoneHint)
    end
    st.entries = ns.Entries(st.role)
    H.Layout(db, st.entries, ns.IconSlots())
    -- out of combat the game's cooldowns are readable: own timers follow them (also right after
    -- a login or /reload, when no own cast was seen yet)
    if not st.inCombat then ns.SyncSpells() end
  end)
  if not ok then H.Dark() end
  ns.UpdateVisibility()
end

function ns.SyncSpells()
  local now = GetTime()
  for _, e in ipairs(st.entries or {}) do
    if e.kind == "spell" then E.SyncSpell(e.name, e.id, now) end
  end
end

-- position ---------------------------------------------------------------------------------

function ns.ApplyPosition()
  H.Build()
  local f = H.frame
  f:ClearAllPoints()
  local p = db.point
  if type(p) == "table" and type(p[1]) == "string" and type(p[4]) == "number" and type(p[5]) == "number" then
    f:SetPoint(p[1], UIParent, p[3] or p[1], p[4], p[5])
  else
    f:SetPoint("CENTER", UIParent, "CENTER", 0, -180)
    -- then held by its top left corner (as a dropped frame): a longer bar or bigger icons grow
    -- to the right and down, the first icon stays
    local l, t = f:GetLeft(), f:GetTop()
    if l and t then
      f:ClearAllPoints()
      f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l, t)
    end
  end
end

-- kept by the top left corner (as in the series): when icons come or go, the first icon and
-- the bar stay where they were dropped
function ns.SavePosition()
  local l, t = H.frame:GetLeft(), H.frame:GetTop()
  if not (l and t) then return end
  db.point = { "TOPLEFT", "UIParent", "BOTTOMLEFT", l, t }
  ns.ApplyPosition()
end

function ns.ResetPosition()
  db.point = false
  ns.ApplyPosition()
end

function ns.ResetSize()
  for _, k in ipairs(SIZE_KEYS) do db[k] = ns.DEFAULTS[k] end
  ns.Relayout()
end

function ns.SetLocked(on)
  db.locked = on and true or false
  H.SetUnlocked(not db.locked)
  ns.Relayout() -- unlocked: empty groups show as grey placeholders
  if ns.RefreshOptions then ns.RefreshOptions() end
end

-- visibility -------------------------------------------------------------------------------

local function GroupAllowed()
  if IsInRaid and IsInRaid() then return db.showRaid end
  if IsInGroup and IsInGroup() then return db.showParty end
  return db.showSolo
end

function ns.ShouldShow()
  if not db then return false end
  if not db.locked or ns.optionsOpen then return true end
  local dead = E.Call(UnitIsDeadOrGhost, "player")
  if dead == true then return false end
  if db.onlyCombat and not st.inCombat then return false end
  return GroupAllowed() and true or false
end

function ns.UpdateVisibility()
  if not H.frame then return end
  local show = ns.ShouldShow()
  if show and not H.frame:IsShown() then H.ResetShadow() end
  H.frame:SetShown(show)
end

-- the tick -----------------------------------------------------------------------------------

local function TankLost()
  if not (E.Call(UnitExists, "target") == true) then return false end
  if E.Call(UnitCanAttack, "player", "target") ~= true then return false end
  local s = E.Threat("player", "target")
  return s ~= nil and s < 2
end

function ns.Tick(now)
  if not db or not H.frame then return end
  st.now = now
  st.unlocked = not db.locked
  st.inGroup = (IsInGroup and IsInGroup()) and true or false
  st.mobOnMe = E.MobOnMe()
  st.tankLost = st.role == "tank" and TankLost() or false
  st.line = E.Line(db, st.role or "dps", st.mobOnMe)
  if st.bandagedUntil and st.bandagedUntil <= now then st.bandagedUntil = nil end
  -- out of combat the bandage debuff is readable: it also counts a bandage from someone else
  if not st.inCombat and C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID then
    local a = E.Call(C_UnitAuras.GetPlayerAuraBySpellID, ns.RECENTLY_BANDAGED)
    local exp = type(a) == "table" and a.expirationTime
    if type(exp) == "number" and not E.IsSecret(exp) and exp > now then st.bandagedUntil = exp end
  end
  H.Update(db, st)
end

-- an error anywhere here darkens the icons
local function SafeTick(now)
  local ok, err = pcall(ns.Tick, now)
  if not ok then
    H.Dark()
    if ns.selfTestNote then ns.selfTestNote(tostring(err))
    elseif acct and acct.debug then ns.Print("tick error: %s", tostring(err)) end
  end
  return ok
end
ns.SafeTick = SafeTick

-- hold: no bright icons until the end of the next fight (a fight already running counts)
-- a second /fhf hold brings the hints back at once (as the series)
local function EndHold()
  if st.hold then
    st.hold, st.holdArmed = false, false
    ns.Print(L.holdOff)
  end
end

function ns.Hold()
  if st.hold then return EndHold() end
  st.hold = true
  st.holdArmed = st.inCombat
  ns.Print(L.holdOn)
end

-- self-test (/fhf selftest): every setting in turn, each for a moment, its errors collected;
-- the settings are put back at the end, also after a /reload in between ---------------------
do
local selfTest
local SELFTEST_WAIT = 0.3 -- seconds per setting: a few updates
-- settings the self-test leaves alone, with the reason; every other setting must be in its steps
-- (a test checks it: a new setting goes into SelfTestSteps or, with a reason, here)
ns.SELFTEST_SKIP = {
  point = "frame position", locked = "unlocking shows the test frame", groups = "groups table",
  dbv = "settings version",
}
local function SelfTestSteps()
  local steps = {}
  local function add(key, ...)
    for _, v in ipairs({ ... }) do steps[#steps + 1] = { { key, v } } end
  end
  for _, k in ipairs({ "calmIcons", "threatIcon", "onlyCombat", "showSolo", "showParty", "showRaid",
    "barBorder", "onTop", "showNews", "fadeFull", "fadeCombat" }) do
    add(k, not db[k])
  end
  add("role", "auto", "tank", "healer", "dps")
  add("thrAggro", 0.1, 0.8)
  add("thrNoAggro", 0.1, 0.8)
  add("thrTank", 0.1, 0.8)
  add("shadowSec", 0, 0.5, 5)
  add("healthText", "percent", "value", "both", "off")
  add("textScale", 0.5, 2)
  add("iconSize", 24, 96)
  add("iconGap", 0, 24)
  add("barLength", 0, 80, 400)
  add("barThickness", 4, 40)
  add("barPosition", "below", "above")
  add("barMarks", "all", "main", "none")
  for _, c in ipairs(H.COLORS) do add("barColor", c.key) end
  add("fadeAlpha", 1, 0.3, 0)
  add("cdShow", 0, 30)
  add("scale", 0.5, 2)
  for _, g in ipairs(ns.GROUPS) do
    local off = {}
    for _, h in ipairs(ns.GROUPS) do off[h] = h ~= g end
    steps[#steps + 1] = { { "groups", off } }
  end
  -- a few settings that work together
  steps[#steps + 1] = { { "barPosition", "above" }, { "barBorder", false }, { "onTop", true } }
  steps[#steps + 1] = { { "role", "tank" }, { "iconSize", 96 }, { "barLength", 80 } }
  steps[#steps + 1] = { { "shadowSec", 5 }, { "healthText", "both" }, { "textScale", 2 } }
  steps[#steps + 1] = { { "fadeAlpha", 0 }, { "fadeFull", false }, { "fadeCombat", true } }
  steps[#steps + 1] = { { "fadeAlpha", 0.3 }, { "fadeFull", true }, { "fadeCombat", true } }
  return steps
end
local function Restore(backup)
  for k, v in pairs(backup) do
    if v == "__nil" then db[k] = nil else db[k] = ns.Profiles.DeepCopy(v) end
  end
  db.selftestBackup = nil
  pcall(ns.Relayout)
  if ns.RefreshOptions then pcall(ns.RefreshOptions) end
end
local function Label(step)
  local parts = {}
  for _, p in ipairs(step) do
    local v = p[2]
    if type(v) == "table" then
      local on = {}
      for _, g in ipairs(ns.GROUPS) do if v[g] then on[#on + 1] = g end end
      v = table.concat(on, "+")
    end
    parts[#parts + 1] = p[1] .. "=" .. tostring(v)
  end
  return table.concat(parts, " ")
end
local function Finish(stopped)
  local t = selfTest
  selfTest = nil
  ns.selfTestNote = nil
  -- the old handler comes back only while ours is still in place: a handler another addon set
  -- during the run stays
  if t.oldHandler then
    local okC, cur = pcall(geterrorhandler)
    if okC and cur == t.ourHandler then pcall(seterrorhandler, t.oldHandler) end
  end
  Restore(t.backup)
  ns.Print("self-test %s: %d of %d settings in %.0f s (%s), your settings are back. %s",
    stopped and "stopped" or "done", t.i, #t.steps, GetTime() - t.start, t.fight and "in combat" or "out of combat",
    #t.list == 0 and "|cff44ff44No errors.|r" or ("|cffff4444" .. #t.list .. " error(s):|r"))
  for _, e in ipairs(t.list) do ns.Print("|cffff4444%s|r", e) end
  if #t.list > 0 then ns.Print(L.bugReport, ns.BUG_URL) end
end
local function Next()
  local t = selfTest
  if not t then return end
  if t.i >= #t.steps then Finish(false) return end
  t.i = t.i + 1
  local step = t.steps[t.i]
  t.label = Label(step)
  for k, v in pairs(t.backup) do
    if v == "__nil" then db[k] = nil else db[k] = ns.Profiles.DeepCopy(v) end
  end
  for _, p in ipairs(step) do db[p[1]] = ns.Profiles.DeepCopy(p[2]) end
  local ok, err = pcall(function()
    st.role = E.Role(db.role)
    st.entries = ns.Entries(st.role)
    H.Layout(db, st.entries, ns.IconSlots())
  end)
  if not ok then t.Note(tostring(err)) end
  ns.UpdateVisibility()
  SafeTick(GetTime())
  if ns.RefreshOptions then
    ok, err = pcall(ns.RefreshOptions)
    if not ok then t.Note(tostring(err)) end
  end
  if t.i % 10 == 0 then ns.Print("self-test: %d of %d", t.i, #t.steps) end
  C_Timer.After(SELFTEST_WAIT, Next)
end
-- for the tests: every setting the steps touch
function ns.SelfTestKeys()
  local keys = {}
  for _, step in ipairs(SelfTestSteps()) do
    for _, p in ipairs(step) do keys[p[1]] = true end
  end
  return keys
end
function ns.SelfTest(arg)
  if arg == "stop" then
    if selfTest then Finish(true) end
    return
  end
  if selfTest or not (db and H.frame and C_Timer and C_Timer.After) then return end
  local steps = SelfTestSteps()
  local backup = {}
  for _, step in ipairs(steps) do
    for _, p in ipairs(step) do
      if backup[p[1]] == nil then
        local v = db[p[1]]
        if v == nil then backup[p[1]] = "__nil" else backup[p[1]] = ns.Profiles.DeepCopy(v) end
      end
    end
  end
  db.selftestBackup = backup -- put back at the next login if the test does not finish
  local t = { steps = steps, i = 0, backup = backup, list = {}, seen = {}, start = GetTime(), fight = st.inCombat }
  function t.Note(msg)
    local line = tostring(t.label) .. ": " .. tostring(msg)
    if not t.seen[line] then t.seen[line] = true; t.list[#t.list + 1] = line end
  end
  selfTest = t
  ns.selfTestNote = t.Note
  -- errors outside the addon's own protection (frame scripts) are noted too
  local okH, old = pcall(geterrorhandler)
  if okH and old and seterrorhandler then
    t.oldHandler = old
    t.ourHandler = function(e)
      -- only this addon's errors: other addons' errors (a raid is full of them) are not ours
      if selfTest and type(e) == "string" and e:find("FullHealthForever", 1, true) then selfTest.Note(e) end
      return old(e)
    end
    pcall(seterrorhandler, t.ourHandler)
  end
  ns.Print("self-test: %d settings, about %.0f s. Your settings come back at the end. /fhf selftest stop ends it.",
    #steps, #steps * SELFTEST_WAIT)
  Next()
end
-- a self-test cut off by a /reload or logout: the settings it changed come back
function ns.SelfTestRecover()
  local backup = db and db.selftestBackup
  if type(backup) ~= "table" then db.selftestBackup = nil return end
  Restore(backup)
  ns.Print("self-test was cut off: your settings are back.")
end
end

-- events -------------------------------------------------------------------------------------

local ev = CreateFrame("Frame")
ns.events = ev
local acc = 0

local function IsMyBandage(spellID)
  for _, id in ipairs(ns.BANDAGES) do
    local _, sid = E.Call(C_Item and C_Item.GetItemSpell, id)
    if sid == spellID then return true end
  end
  return false
end

local function OnEvent(_, event, a1, a2, a3)
  if event == "ADDON_LOADED" then
    if a1 ~= "FullHealthForever" then return end
    FullHealthForeverDB = type(FullHealthForeverDB) == "table" and FullHealthForeverDB or {}
    acct = FullHealthForeverDB
    CopyDefaults(acct, ACCOUNT_DEFAULTS)
    if acct.language ~= "auto" and ns.SetLanguage then ns.SetLanguage(acct.language) end
    return
  end
  if not acct then return end
  if event == "PLAYER_LOGIN" then
    -- a reload in combat: the fight is known before anything is placed or shown
    st.inCombat = InCombatLockdown and InCombatLockdown() or false
    ns.Profiles.Init(acct)
    H.Build()
    ns.ApplyProfile()
    if ns.InitOptions then pcall(ns.InitOptions) end
    ns.SelfTestRecover()
    -- a short tip on the very first login, afterwards one line only when the version or the
    -- test build changes; a new version may bring a short "what's new" window
    if acct.seenVersion == nil then
      ns.Print(L.firstRun)
    elseif acct.seenVersion ~= ns.VERSION or (ns.BUILD and acct.seenBuild ~= ns.BUILD) then
      ns.Print(L.loaded, ns.VersionText())
      -- a new version: the newest news the player has not seen yet (none: nothing)
      if acct.seenVersion ~= ns.VERSION and ns.NewsAfterUpdate then
        acct.newsPending = ns.NewsAfterUpdate(acct.seenVersion, ns.VERSION) or acct.newsPending
      end
    end
    -- news wait until they were shown: a quick /reload or a long loading screen does not lose
    -- them (a few seconds later: the game closes open windows when the loading screen ends)
    if acct.newsPending and ns.ShowNews and C_Timer and C_Timer.After then
      C_Timer.After(5, function()
        local okN, shown = pcall(ns.ShowNews, acct.newsPending)
        if okN and not shown then acct.newsPending = nil end
      end)
    end
    acct.seenVersion, acct.seenBuild = ns.VERSION, ns.BUILD
  elseif not db then
    return
  elseif event == "PLAYER_REGEN_DISABLED" then
    st.inCombat = true
    if not db.locked then
      H.frame:StopMovingOrSizing() -- dragged right now: it stays where it is
      ns.SavePosition()
      ns.SetLocked(true)
      ns.Print(L.autoLocked)
    end
    if st.hold then st.holdArmed = true end
    ns.UpdateVisibility()
  elseif event == "PLAYER_REGEN_ENABLED" then
    st.inCombat = false
    if st.hold and st.holdArmed then EndHold() end
    ns.UpdateVisibility()
    ns.Relayout() -- items used up, spell book changes waited for the end of the fight; own
    -- timers follow the game's cooldowns again
  elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
    if a1 ~= "player" or E.IsSecret(a3) or type(a3) ~= "number" then return end
    E.OnOwnCast(a3, GetTime())
    if IsMyBandage(a3) then st.bandagedUntil = GetTime() + ns.BANDAGE_LOCK end
  elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_ROLES_ASSIGNED" or event == "SPELLS_CHANGED"
    or event == "PLAYER_LEVEL_UP" or event == "BAG_UPDATE_DELAYED" then
    if not st.inCombat or event == "BAG_UPDATE_DELAYED" then ns.Relayout() end
    ns.UpdateVisibility()
  elseif event == "UNIT_HEALTH" then
    -- a secret unit is never compared: checked first
    if not E.IsSecret(a1) and type(a1) == "string" and a1 ~= "player" then return end
    H.HealthChanged(GetTime(), db)
  elseif event == "PLAYER_DEAD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
    ns.UpdateVisibility()
  end
end

ev:SetScript("OnEvent", function(...)
  local ok, err = pcall(OnEvent, ...)
  if not ok then
    H.Dark()
    if acct and acct.debug then ns.Print("event error: %s", tostring(err)) end
  end
end)
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
  "GROUP_ROSTER_UPDATE", "PLAYER_ROLES_ASSIGNED", "SPELLS_CHANGED", "PLAYER_LEVEL_UP",
  "BAG_UPDATE_DELAYED", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST" }) do
  pcall(ev.RegisterEvent, ev, e)
end
for _, e in ipairs({ "UNIT_SPELLCAST_SUCCEEDED", "UNIT_HEALTH" }) do
  if not pcall(ev.RegisterUnitEvent, ev, e, "player") then pcall(ev.RegisterEvent, ev, e) end
end

ev:SetScript("OnUpdate", function(_, elapsed)
  acc = acc + (elapsed or 0)
  if acc < 0.1 then return end
  acc = 0
  if H.frame and H.frame:IsShown() then SafeTick(GetTime()) end
end)

-- commands -----------------------------------------------------------------------------------

local function Help()
  ns.Print(L.helpHead, ns.VersionText())
  for _, k in ipairs({ "helpConfig", "helpLock", "helpHold", "helpReset", "helpProfile", "helpStatus",
    "helpSelftest", "helpNews" }) do
    ns.Print(L[k])
  end
  ns.Print(L.bugReport, ns.BUG_URL)
end

-- technical lines for bug reports: English on purpose, no names
local function Status()
  ns.Print("v%s role=%s line=%d%% mobOnMe=%s hold=%s combat=%s danger=%s", ns.VersionText(), tostring(st.role),
    math.floor((st.line or 0) * 100 + 0.5), tostring(st.mobOnMe), tostring(st.hold), tostring(st.inCombat),
    tostring(H.dangerOk))
  local parts = {}
  for _, e in ipairs(st.entries or {}) do
    parts[#parts + 1] = e.group .. ":" .. e.kind .. ":" .. tostring(e.id)
  end
  ns.Print("icons: %s", #parts > 0 and table.concat(parts, " ") or "none")
  ns.Print(L.bugReport, ns.BUG_URL)
end

SLASH_FULLHEALTHFOREVER1 = "/fhf"
SlashCmdList.FULLHEALTHFOREVER = function(msg)
  local cmd, rest = (msg or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
  if cmd == "help" then return Help() end
  if not db then return end
  if cmd == "" or cmd == "config" or cmd == "options" then
    if ns.ToggleOptions then ns.ToggleOptions() end
  elseif cmd == "lock" then
    ns.SetLocked(true)
    ns.Print(L.locked)
  elseif cmd == "unlock" then
    ns.SetLocked(false)
    ns.Print(L.unlocked)
  elseif cmd == "hold" then
    ns.Hold()
  elseif cmd == "reset" and rest == "size" then
    ns.ResetSize()
    if ns.RefreshOptions then ns.RefreshOptions() end
    ns.Print(L.sizeReset)
  elseif cmd == "reset" then
    ns.ResetPosition()
    ns.Print(L.posReset)
  elseif cmd == "scale" then
    local n = tonumber(rest)
    if n and n >= 50 and n <= 200 then
      db.scale = math.floor(n + 0.5) / 100
      ns.Relayout()
    end
    ns.Print(L.scaleNow, math.floor((db.scale or 1) * 100 + 0.5))
  elseif cmd == "selftest" then
    ns.SelfTest(rest)
  elseif cmd == "news" then
    if not (ns.ShowNews and ns.ShowNews(ns.VERSION, true)) then ns.Print(L.newsNone) end
  elseif cmd == "profile" then
    if rest == "own" or rest == "shared" then
      if ns.Profiles.Use(rest) then
        ns.Print(rest == "own" and L.profOwn or L.profShared)
      else
        ns.Print(L.profNone)
      end
    else
      ns.Print(ns.Profiles.IsOwn() and L.profOwn or L.profShared)
    end
  elseif cmd == "status" then
    Status()
  elseif cmd == "debug" then
    acct.debug = not acct.debug
    ns.Print("debug %s", acct.debug and "on" or "off")
  else
    ns.Print(L.unknown)
  end
end

-- the addon menu at the minimap: left-click settings, right-click unlocks the frame to move it
-- (a second right-click locks it); a tooltip like the other addons of the series
function FullHealthForever_OnCompartmentClick(_, button)
  if not db then return end
  if button == "RightButton" then
    ns.SetLocked(not db.locked)
    ns.Print(db.locked and L.locked or L.unlocked)
  elseif ns.ToggleOptions then
    ns.ToggleOptions()
  end
end

function FullHealthForever_OnCompartmentEnter(_, frame)
  local a = ns.Skin and ns.Skin.ACCENT or { 0.88, 0.2, 0.24 }
  GameTooltip:SetOwner(frame or UIParent, "ANCHOR_LEFT")
  GameTooltip:AddDoubleLine(L.addonName, "v" .. ns.VERSION, a[1], a[2], a[3], 1, 0.82, 0)
  GameTooltip:AddDoubleLine(L.cmpLeft, L.cmpSettings, 1, 0.82, 0, 1, 1, 1)
  GameTooltip:AddDoubleLine(L.cmpRight, (db and not db.locked) and L.cmpLock or L.cmpMove, 1, 0.82, 0, 1, 1, 1)
  GameTooltip:Show()
end

function FullHealthForever_OnCompartmentLeave()
  GameTooltip:Hide()
end
