-- 0.1.7: the rest of the mana bar's look: health numbers, bar colours, fading, icons shown
-- before they are ready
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

local function slot(ns, group)
  for _, s in ipairs(ns.HUD.slots) do
    if s.entry and s.entry.group == group then return s end
  end
end

local function wait(sec) for _ = 1, math.floor(sec * 10 + 0.5) do M.tick(0.1) end end

test("health numbers as the mana numbers by default; older percent settings move over once", function()
  local ns = setup()
  M.tick(0.1)
  eq(ns.HUD.text:GetText(), "1000 / 1000")
  M.reset()
  FullHealthForeverDB = { seenVersion = "0.1.6", profiles = { Shared = { healthText = "percent", dbv = 3 } } }
  ns = M.load()
  M.fire("ADDON_LOADED", "FullHealthForever")
  M.fire("PLAYER_LOGIN")
  eq(ns.DB().healthText, "value")
  ns.DB().healthText = "percent"
  ns.ApplyProfile()
  eq(ns.DB().healthText, "percent", "a choice made afterwards stays")
end)

test("bar colours: each has a name in every language and paints the bar", function()
  local ns = setup()
  for _, c in ipairs(ns.HUD.COLORS) do
    ok(ns.L["col_" .. c.key], "name of " .. c.key)
    ns.DB().barColor = c.key
    ns.Relayout()
    eq(ns.HUD.painted.key, c.key)
  end
  ns.DB().barColor = "nonsense"
  ns.Relayout()
  eq(ns.HUD.painted.key, "green", "unknown: the default")
end)

test("fading at full health: smooth, back when health is lost, never in combat, never unlocked", function()
  local ns, S = setup()
  local H = ns.HUD
  ns.DB().fadeAlpha = 0.3
  wait(6)
  eq(M.seen(H.bar), 0.3, "faded at full health")
  eq(M.seen(H.textBox), 0.3, "its text too")
  ok(M.seen(slot(ns, "potion").base) == 0, "icons are not part of it")
  S.hpPct = 0.9
  M.fire("UNIT_HEALTH", "player")
  M.tick(0.1)
  eq(M.seen(H.bar), 1, "health lost: back at once")
  S.hpPct = 1
  M.fire("UNIT_HEALTH", "player")
  M.tick(0.1)
  eq(M.seen(H.bar), 1, "full again: waits first")
  wait(3)
  local mid = M.seen(H.bar)
  ok(mid < 1 and mid > 0.3, "then fades smoothly: " .. mid)
  wait(3)
  eq(M.seen(H.bar), 0.3)
  M.combat(true)
  M.tick(0.1)
  eq(M.seen(H.bar), 1, "in combat fully shown")
  ns.DB().fadeCombat = true
  wait(6)
  eq(M.seen(H.bar), 0.3, "also in combat when asked")
  M.combat(false)
  ns.DB().fadeCombat = false
  SlashCmdList.FULLHEALTHFOREVER("unlock")
  M.tick(0.1)
  eq(M.seen(H.bar), 1, "unlocked: fully shown")
  SlashCmdList.FULLHEALTHFOREVER("lock")
  -- after a fight: fades also with health missing
  ns.DB().fadeFull = false
  S.hpPct = 0.5
  wait(6)
  eq(M.seen(H.bar), 0.3, "after a fight, health missing")
end)

test("before ready: in danger a potion with 3 s of cooldown left shows grey with a countdown", function()
  local ns, S = setup()
  local s = slot(ns, "potion")
  S.time = 1000
  S.items[858].start, S.items[858].dur = M.S.time - 117, 120
  S.hpPct, S.threat = 0.6, 3
  M.combat(true)
  M.tick(0.1)
  eq(M.seen(s.soon), 0, "no danger: nothing")
  S.hpPct = 0.2
  M.tick(0.1)
  ok(M.seen(s.soon) > 0, "danger: grey, counting down")
  eq(M.seen(s.bright), 0, "not lit yet")
  eq(s.cdStart, S.items[858].start)
  S.items[858].start = M.S.time - 100 -- 20 s left
  M.tick(0.1)
  eq(M.seen(s.soon), 0, "more than 5 s left: nothing yet")
  ns.DB().cdShow = 30
  M.tick(0.1)
  ok(M.seen(s.soon) > 0, "30 s setting")
  ns.DB().cdShow = 0
  M.tick(0.1)
  eq(M.seen(s.soon), 0, "off")
  -- ready: lit, the grey one gone
  ns.DB().cdShow = 5
  S.items[858].start, S.items[858].dur = 0, 0
  M.tick(0.1)
  eq(M.seen(s.bright), 1)
  eq(M.seen(s.soon), 0)
end)

test("what's new window: the same switch as in the settings, with the same name", function()
  local ns = setup()
  SlashCmdList.FULLHEALTHFOREVER("news")
  local nw = ns.NewsWindow()
  ok(nw.again and nw.again:IsShown(), "the box is there")
  eq(nw.again.label:GetText(), ns.L.optShowNews, "named as in the settings")
  ok(nw.again:GetChecked(), "ticked while news are on")
  nw.again:SetChecked(false)
  nw.again.scripts.OnClick(nw.again)
  eq(ns.DB().showNews, false, "switched off")
  eq(ns.ShowNews("0.1.4"), false, "no window on its own")
  nw:Hide()
  SlashCmdList.FULLHEALTHFOREVER("news")
  ok(ns.NewsWindow():IsShown(), "/fhf news shows it anyway")
  ok(not ns.NewsWindow().again:GetChecked(), "not ticked")
  nw.again:SetChecked(true)
  nw.again.scripts.OnClick(nw.again)
  eq(ns.DB().showNews, true, "back on")
end)
