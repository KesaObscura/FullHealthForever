-- 0.1.5: fixes from the review (items above the level, profile change during the self-test or a
-- fight, reload in combat, cooldowns after a reload, no group role, the bar keeps its place,
-- news that wait, commands as the series)
local M, test, eq, ok = T.M, T.test, T.eq, T.ok

local function setup(opts)
  M.reset(opts)
  local S = M.S
  S.items[858] = { count = 3, spell = 440 }
  S.items[5509] = { count = 1, spell = 6262 }
  S.items[2581] = { count = 5, spell = 1159 }
  S.book = { { id = 13908, name = "Desperate Prayer" } }
  if opts and opts.before then opts.before(S) end
  return M.login(), S
end

local function chatHas(pattern)
  for _, line in ipairs(M.chat) do if line:find(pattern, 1, true) then return true end end
  return false
end

local function entry(ns, group)
  for _, e in ipairs(ns.state.entries) do if e.group == group then return e end end
end

test("a potion or healthstone above your level is skipped: the next one down shows", function()
  local ns, S = setup({ before = function(S)
    S.level = 20
    S.items[13446] = { count = 2, spell = 17534, minLevel = 45 } -- Major Healing Potion
    S.items[19013] = { count = 1, spell = 23476, minLevel = 48 } -- Major Healthstone
  end })
  eq(entry(ns, "potion").id, 858, "the usable potion")
  eq(entry(ns, "stone").id, 5509, "the usable healthstone")
  S.level = 50
  ns.Relayout()
  eq(entry(ns, "potion").id, 13446, "level reached: the strongest")
  eq(entry(ns, "stone").id, 19013)
end)

test("a profile change during the self-test: both profiles keep their settings", function()
  local ns = setup()
  ns.DB().iconSize = 40
  SlashCmdList.FULLHEALTHFOREVER("profile own")
  local own = ns.DB()
  own.iconSize = 60
  SlashCmdList.FULLHEALTHFOREVER("profile shared")
  local shared = ns.DB()
  SlashCmdList.FULLHEALTHFOREVER("selftest")
  for _ = 1, 15 do table.remove(M.timers, 1).fn() end -- partway (icon sizes changed)
  SlashCmdList.FULLHEALTHFOREVER("profile own")
  M.runTimers()
  eq(shared.iconSize, 40, "the profile it started in is back")
  eq(shared.selftestBackup, nil)
  eq(own.iconSize, 60, "the other profile untouched")
  eq(own.selftestBackup, nil)
end)

test("a profile picked in a fight keeps the frame locked", function()
  local ns, S = setup()
  SlashCmdList.FULLHEALTHFOREVER("profile own")
  ns.DB().locked = false
  SlashCmdList.FULLHEALTHFOREVER("profile shared")
  M.combat(true)
  SlashCmdList.FULLHEALTHFOREVER("profile own")
  eq(ns.DB().locked, true, "locked")
  ok(not ns.HUD.lockBtn:IsShown(), "no unlocked frame in the fight")
end)

test("a fight starting while the frame is dragged: it stays where it is, locked", function()
  local ns = setup()
  SlashCmdList.FULLHEALTHFOREVER("unlock")
  local f = ns.HUD.frame
  f:StartMoving()
  f.GetLeft = function() return 200 end
  f.GetTop = function() return 400 end
  M.combat(true)
  eq(f.moving, false, "dragging stopped")
  eq(ns.DB().point[4], 200)
  eq(ns.DB().point[5], 400)
  eq(ns.DB().locked, true)
end)

test("/reload in combat with 'only in combat': the frame shows at once", function()
  M.reset()
  FullHealthForeverDB = { seenVersion = "0.1.5", profiles = { Shared = { onlyCombat = true, dbv = 2 } } }
  M.S.combat = true
  local ns = M.load()
  M.fire("ADDON_LOADED", "FullHealthForever")
  M.fire("PLAYER_LOGIN")
  ok(ns.HUD.frame:IsShown(), "shown in the fight")
  eq(ns.state.inCombat, true)
end)

test("a defensive on cooldown before a /reload is not shown as ready", function()
  local ns = setup({ before = function(S)
    S.spellCdTime = { [13908] = { 50, 600 } } -- cast at 50, 10 minutes; now 100
  end })
  local e = entry(ns, "defensive")
  ok(e, "defensive there")
  eq(ns.Engine.SpellReady(e.name, e.id, M.S.time), false, "still on cooldown")
end)

test("no role in the group: the damage dealer lines, said once in chat and in the settings", function()
  local ns, S = setup()
  S.inGroup, S.role = true, "NONE"
  M.fire("GROUP_ROSTER_UPDATE")
  eq(ns.state.role, "dps")
  eq(ns.state.roleNone, true)
  ok(chatHas("no role in this group"), "chat hint")
  local n = #M.chat
  M.fire("GROUP_ROSTER_UPDATE")
  eq(#M.chat, n, "only once")
  S.role = "TANK"
  M.fire("GROUP_ROSTER_UPDATE")
  eq(ns.state.role, "tank")
  eq(ns.state.roleNone, false)
  ns.DB().role = "healer"
  S.role = "NONE"
  ns.Relayout()
  eq(ns.state.roleNone, false, "a role picked in the settings counts")
end)

test("the bar keeps its place when every icon goes and comes back", function()
  local ns, S = setup()
  local H = ns.HUD
  local function barY() return H.bar.points[1][5] end
  local y, h = barY(), H.frame.h
  S.items[858].count, S.items[5509].count, S.items[2581].count = 0, 0, 0
  S.book = {}
  ns.Relayout()
  eq(#ns.state.entries, 0, "no icons")
  eq(barY(), y, "bar not moved")
  eq(H.frame.h, h, "frame not resized")
end)

test("heals and shields without an answer from the game: nothing stays on the bar", function()
  local ns = setup()
  M.tick(0.2)
  _G.UnitGetIncomingHeals = function() return nil end
  _G.UnitGetTotalAbsorbs = function() return nil end
  M.tick(0.2)
  eq(ns.HUD.incoming.value, 0)
  eq(ns.HUD.absorb.value, 0)
end)

test("news wait until they were shown: a quick /reload does not lose them", function()
  M.reset()
  local ns = M.load()
  FullHealthForeverDB = { seenVersion = "0.1.3" }
  M.fire("ADDON_LOADED", "FullHealthForever")
  M.fire("PLAYER_LOGIN")
  eq(FullHealthForeverDB.newsPending, "0.1.4", "the news of 0.1.4 wait")
  -- /reload before the window came
  local saved = FullHealthForeverDB
  M.reset()
  ns = M.load()
  FullHealthForeverDB = saved
  M.fire("ADDON_LOADED", "FullHealthForever")
  M.fire("PLAYER_LOGIN")
  M.runTimers()
  ok(ns.NewsWindow() and ns.NewsWindow():IsShown(), "shown after the reload")
  eq(FullHealthForeverDB.newsPending, nil, "seen now")
  eq(FullHealthForeverDB.profiles.Shared.newsPending, nil, "account key, not in a profile")
  eq(FullHealthForeverDB.profiles.Shared.seenBuild, nil)
end)

test("commands as the series: /fhf opens the settings, a second /fhf hold ends the hold", function()
  local ns = setup()
  SlashCmdList.FULLHEALTHFOREVER("")
  ok(ns.OptionsWindow():IsShown(), "settings open")
  SlashCmdList.FULLHEALTHFOREVER("hold")
  eq(ns.state.hold, true)
  SlashCmdList.FULLHEALTHFOREVER("hold")
  eq(ns.state.hold, false, "back at once")
  ok(chatHas("Hints are back."))
end)

test("/fhf selftest as Full Mana Forever: only this addon's errors, another addon's handler stays", function()
  local ns = setup()
  SlashCmdList.FULLHEALTHFOREVER("selftest")
  local h = geterrorhandler()
  pcall(h, "Interface/AddOns/OtherAddon/x.lua:1: boom")
  pcall(h, "Interface/AddOns/FullHealthForever/HUD.lua:1: ours")
  local other = function() end
  seterrorhandler(other) -- another addon takes over during the run
  M.runTimers()
  ok(chatHas("1 error(s)"), "one error: ours")
  ok(chatHas("HUD.lua:1: ours"))
  ok(not chatHas("OtherAddon"), "the other addon's error is not listed")
  eq(geterrorhandler(), other, "the other addon's handler stays")
  -- about 20 s, as Full Mana Forever's
  ok(chatHas("self-test: "), "start line")
end)
